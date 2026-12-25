defmodule TwitchService.Chat.OverlayPlug do
  @moduledoc """
  Live chat overlay for OBS (Browser Source).

    * `GET /`        - the overlay page (transparent background, newest message at the bottom)
    * `GET /stream`  - Server-Sent Events: one rendered message per event

  Mount it in a Phoenix router with `forward "/overlay/chat", TwitchService.Chat.OverlayPlug`,
  or serve it alone with `{Bandit, plug: TwitchService.Chat.OverlayPlug, port: 4001}`.

  URL options (all optional):

    * `max`         - messages kept on screen, default 30 (1..200)
    * `fade`        - seconds before a message fades out, default 0 = never (0..3600)
    * `timestamps`  - 1 to show times
    * `badges`, `replies`, `colors`, `animated` - set to 0 to turn off
    * `scale`       - emote size: 1.0 | 2.0 | 3.0
    * `theme`       - dark | light (emote background theme)
    * `style`       - name of an extra stylesheet, `priv/overlay/styles/<name>.css`,
                      applied on top of `priv/overlay/chat.css`
    * `key`         - required only if `config :twitch_service, :overlay_key, "..."` is set

  Style it further with the Custom CSS box of the OBS Browser Source: every
  element has a `chat-...` class (see `TwitchService.Chat.Renderer`).
  """
  use Plug.Router

  alias TwitchService.Chat.{CssWatcher, Live, Renderer, Store}

  # Change to your OTP app name if different (used for the optional access key).
  @app :twitch_tools

  plug Plug.Static, at: "/assets", from: {:twitch_tools, "priv/overlay/chat/assets"}
  plug :match
  plug :fetch_query_params
  plug :authorize
  plug :dispatch

  get "/" do
    send_page(conn)
  end

  get "/stream" do
    stream(conn)
  end

  get "/style.css" do
    css = CssWatcher.read(conn.query_params["style"])

    conn
    |> put_resp_content_type("text/css")
    |> put_resp_header("cache-control", "no-store")
    |> send_resp(200, css)
  end

  match _ do
    send_resp(conn, 404, "Not found")
  end

  ## Access key (optional)

  defp authorize(conn, _opts) do
    case Application.get_env(@app, :overlay_key) do
      nil ->
        conn

      key ->
        given = conn.query_params["key"] || ""

        if Plug.Crypto.secure_compare(given, key) do
          conn
        else
          conn |> send_resp(403, "Forbidden") |> halt()
        end
    end
  end

  ## Page

  defp send_page(conn) do
    params = conn.query_params
    opts = renderer_opts(params)
    max = int(params["max"], 30, 1, 200)
    fade = int(params["fade"], 0, 0, 3600)

    box =
      [
        {"width", int(params["width"], 0, 0, 4000), "right:auto;"},
        {"height", int(params["height"], 0, 0, 4000), ""}
      ]
      |> Enum.filter(fn {_, v, _} -> v > 0 end)
      |> Enum.map_join("", fn {prop, v, extra} -> "#{prop}:#{v}px;#{extra}" end)

    list_opts =
      if fade > 0,
        do: [limit: max, since: DateTime.add(DateTime.utc_now(), -fade, :second)],
        else: [limit: max]

    backlog = list_opts |> Store.list_recent() |> Enum.map(&Renderer.render_message(&1, opts))

    last_id =
      case Store.list_recent(limit: 1) do
        [%{id: id}] -> id
        _ -> 0
      end

    stream_path = "/" <> Enum.join(conn.script_name ++ ["stream"], "/")

    # Carry the access key (if any) over to the stylesheet request.
    css_query =
      URI.encode_query(
        [v: CssWatcher.version()] ++
          if(params["key"], do: [key: params["key"]], else: []) ++
          if(params["style"], do: [style: params["style"]], else: [])
      )

    css_href = "/" <> Enum.join(conn.script_name ++ ["style.css"], "/") <> "?" <> css_query

    conn
    |> put_resp_content_type("text/html")
    |> put_resp_header("cache-control", "no-store")
    |> send_resp(200, html(backlog, stream_path, css_href, box, max, fade, last_id))
  end

  defp html(backlog, stream_path, css_href, box, max, fade, last_id) do
    """
    <!doctype html>
    <html>
    <head>
    <meta charset="utf-8">
    <title>Chat overlay</title>
    <style>
    html, body { margin: 0; background: transparent; overflow: hidden; }
    #log {
      position: fixed; left: 0; right: 0; bottom: 0; padding: 8px; box-sizing: border-box;
      color: #fff; font: 700 20px/1.35 system-ui, sans-serif;
      text-shadow: 0 0 3px #000, 0 0 3px #000, 1px 1px 2px #000;
    }
    .chat-message { animation: chat-in .25s ease-out; transition: opacity .5s; }
    .chat-message.out { opacity: 0; }
    @keyframes chat-in { from { opacity: 0; transform: translateY(6px); } to { opacity: 1; transform: none; } }
    #{Renderer.default_css("chat")}
    </style>
    <link rel="stylesheet" id="user-css" href="#{Renderer.escape(css_href)}">
    </head>
    <body data-stream="#{Renderer.escape(stream_path)}" data-max="#{max}" data-fade="#{fade}" data-last="#{last_id}">
    <div id="log" style="#{box}">#{backlog}</div>
    <script>
    (function () {
      var d = document.body.dataset;
      var log = document.getElementById("log");
      var max = parseInt(d.max, 10);
      var fade = parseInt(d.fade, 10) * 1000;
      var lastId = parseInt(d.last, 10) || 0;

      function arm(el) {
        if (fade > 0) {
          setTimeout(function () {
            el.classList.add("out");
            setTimeout(function () { el.remove(); }, 600);
          }, fade);
        }
      }
      function leave(el) {
        el.classList.add("out");
        setTimeout(function () { el.remove(); }, 600);
      }
      function fit() {
        var top = log.getBoundingClientRect().top +
                  parseFloat(getComputedStyle(log).paddingTop);
        // animate out the messages cut off at the top, but never the last one
        var items = log.querySelectorAll(":scope > :not(.out)");
        for (var i = 0; i < items.length - 1; i++) {
          if (items[i].getBoundingClientRect().top >= top - 0.5) break;
          leave(items[i]);
        }
      }
      function trim() {
        var items = log.querySelectorAll(":scope > :not(.out)");
        for (var i = 0; i < items.length - max; i++) leave(items[i]);
        fit();
      }

      Array.prototype.forEach.call(log.children, arm);
      trim();                                    // initial backlog
      window.addEventListener("load", trim);
      window.addEventListener("resize", trim);
      log.addEventListener("load", trim, true);  // emotes finishing loading change heights

      var params = new URLSearchParams(location.search);
      params.set("after", lastId);
      var es = new EventSource(d.stream + "?" + params.toString());
      var link = document.getElementById("user-css");
      es.addEventListener("css", function (e) {
        var u = new URL(link.href);
        u.searchParams.set("v", e.data);
        link.href = u.toString();
      });
      es.onmessage = function (e) {
        log.insertAdjacentHTML("beforeend", JSON.parse(e.data));
        arm(log.lastElementChild);
        trim();
      };
    })();
    </script>
    </body>
    </html>
    """
  end

  ## Server-Sent Events

  defp stream(conn) do
    opts = renderer_opts(conn.query_params)

    # Subscribe first, then replay what was missed, so nothing falls in the gap.
    Live.subscribe()
    after_id = after_id(conn)

    conn =
      conn
      |> put_resp_header("content-type", "text/event-stream")
      |> put_resp_header("cache-control", "no-cache")
      |> put_resp_header("x-accel-buffering", "no")
      |> send_chunked(200)

    case replay(conn, after_id, opts) do
      {:ok, conn, last_id} -> loop(conn, last_id, opts)
      {:error, conn} -> conn
    end
  end

  defp replay(conn, nil, _opts), do: {:ok, conn, 0}

  defp replay(conn, after_id, opts) do
    [after_id: after_id, limit: 100]
    |> Store.list_recent()
    |> Enum.reduce_while({:ok, conn, after_id}, fn msg, {:ok, conn, _} ->
      case push_message(conn, msg, opts) do
        {:ok, conn} -> {:cont, {:ok, conn, msg.id}}
        {:error, _} -> {:halt, {:error, conn}}
      end
    end)
  end

  defp loop(conn, last_id, opts) do
    receive do
      {:chat_message, %{id: id}} when id <= last_id ->
        loop(conn, last_id, opts)

      {:chat_message, msg} ->
        case push_message(conn, msg, opts) do
          {:ok, conn} -> loop(conn, msg.id, opts)
          {:error, _} -> conn
        end

      {:css_changed, version} ->
        case chunk(conn, "event: css\ndata: #{version}\n\n") do
          {:ok, conn} -> loop(conn, last_id, opts)
          {:error, _} -> conn
        end
    after
      15_000 ->
        # Comment line keeps the connection alive through proxies and idle timeouts.
        case chunk(conn, ": ping\n\n") do
          {:ok, conn} -> loop(conn, last_id, opts)
          {:error, _} -> conn
        end
    end
  end

  defp push_message(conn, msg, opts) do
    html = Renderer.render_message(msg, opts)
    chunk(conn, "id: #{msg.id}\ndata: #{Jason.encode!(html)}\n\n")
  end

  # EventSource resends the last id it saw when it reconnects, which lets us replay.
  defp after_id(conn) do
    case get_req_header(conn, "last-event-id") do
      [value | _] -> parse_id(value)
      [] -> parse_id(conn.query_params["after"])
    end
  end

  defp parse_id(value) when is_binary(value) do
    case Integer.parse(value) do
      {n, ""} when n >= 0 -> n
      _ -> nil
    end
  end

  defp parse_id(_), do: nil

  ## Options

  defp renderer_opts(params) do
    [
      prefix: "chat",
      show_timestamp: flag(params["timestamps"], false),
      show_badges: flag(params["badges"], true),
      show_replies: flag(params["replies"], true),
      show_color: flag(params["colors"], true),
      animated_emotes: flag(params["animated"], true),
      emote_scale: Enum.find(~w(1.0 2.0 3.0), "2.0", &(&1 == params["scale"])),
      emote_theme: if(params["theme"] == "light", do: "light", else: "dark")
    ]
  end

  defp flag(nil, default), do: default
  defp flag(value, _default), do: value in ["1", "true", "on"]

  defp int(value, default, lo, hi) do
    case Integer.parse(value || "") do
      {n, _} -> n |> Kernel.max(lo) |> Kernel.min(hi)
      :error -> default
    end
  end
end
