defmodule TwitchService.Precious.OverlayPlug do
  @moduledoc """
  Scoreboard page for an OBS Browser Source (or any iframe), transparent
  background, refreshed every few seconds.

  Mount it in your router, outside the `:browser` pipeline (which would forbid
  embedding):

      forward "/overlay/precious", TwitchService.Precious.OverlayPlug

  URL options (all optional):

    * `limit`  - rows shown, default 10 (1..100)
    * `month`  - `YYYY-MM`, default the current month
    * `title`  - 0 to hide the title
    * `owner`  - 0 to hide the current owner line
    * `every`  - seconds between refreshes, default 10 (2..3600)
    * `key`    - required only if `config :twitch_tools, :overlay_key` is set

  Style it in `priv/overlay/precious.css` (changes show at the next refresh) or
  in the Custom CSS box of the OBS source.
  """
  use Plug.Router

  alias TwitchService.Chat.Renderer
  alias TwitchService.Games
  alias TwitchService.Precious.Scores

  @months ~w(janvier février mars avril mai juin juillet août septembre octobre novembre décembre)

  plug Plug.Static, at: "/assets", from: {:twitch_tools, "priv/overlay/precious/assets"}
  plug :match
  plug :fetch_query_params
  plug :authorize
  plug :dispatch

  get "/" do
    every = int(conn.query_params["every"], 10, 2, 3600)
    path = "/" <> Enum.join(conn.script_name ++ ["board"], "/")

    send_html(conn, page(board(conn.query_params), path, every))
  end

  get "/board" do
    send_html(conn, board(conn.query_params))
  end

  match _ do
    send_resp(conn, 404, "Not found")
  end

  defp authorize(conn, _opts) do
    case Application.get_env(:twitch_tools, :overlay_key) do
      nil ->
        conn

      key ->
        if Plug.Crypto.secure_compare(conn.query_params["key"] || "", key),
          do: conn,
          else: conn |> send_resp(403, "Forbidden") |> halt()
    end
  end

  defp send_html(conn, body) do
    conn
    |> put_resp_content_type("text/html")
    |> put_resp_header("cache-control", "no-store")
    |> send_resp(200, body)
  end

  defp board(params) do
    month = month(params["month"])
    max = int(params["max"], 10, 1, 100)
    IO.inspect month
    rows = Scores.leaderboard(month, int(params["limit"], 10, 1, 100))
    owner = Games.info("precious")

    render(month, rows, owner, params)
  end

  @doc false
  def render(month, rows, owner, params \\ %{}) do
    title =
      if params["title"] != "0",
        do: [
          ~s(<h1 class="precious-title">Course au précieux de ),
          Enum.at(@months, month.month - 1),
          " ",
          to_string(month.year),
          "</h1>"
        ],
        else: []

    holder =
      if params["owner"] != "0" && owner && owner.owner_name,
        do: [
          ~s(<p class="precious-owner">Détenteur : <strong>),
          Renderer.escape(owner.owner_name),
          "</strong></p>"
        ],
        else: []

    body =
      if rows == [] do
        ~s(<p class="precious-empty">Aucun point pour le moment.</p>)
      else
        [~s(<table class="precious-table"><tbody>), Enum.map(rows, &row(&1, owner)), "</tbody></table>"]
      end

    IO.iodata_to_binary(["<style>", css(), "</style>", title, holder, body])
  end

  defp row(row, owner) do
    holding = if owner && owner.owner_id == row.user_id, do: " precious-row--owner", else: ""

    [
      ~s(<tr class="precious-row precious-row--),
      to_string(row.rank),
      holding,
      ~s("><td class="precious-rank">),
      to_string(row.rank),
      ~s(</td><td class="precious-name">),
      Renderer.escape(row.name),
      ~s(</td><td class="precious-points">),
      Scores.format(Decimal.round(row.points, 0, :floor)),
      "</td></tr>"
    ]
  end

  defp css do
    path = Path.join(:code.priv_dir(:twitch_tools), "overlay/precious.css")

    case File.read(path) do
      {:ok, css} -> css
      _ -> ""
    end
  end

  defp month(value) do
    with value when is_binary(value) <- value,
         {:ok, date} <- Date.from_iso8601(value <> "-01") do
      date
    else
      _ -> Scores.month_of()
    end
  end

  defp int(value, default, lo, hi) do
    case Integer.parse(value || "") do
      {n, _} -> n |> Kernel.max(lo) |> Kernel.min(hi)
      :error -> default
    end
  end

  defp page(board, path, every) do
    """
    <!doctype html>
    <html lang="fr">
    <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Course au précieux</title>
    <style>html, body { margin: 0; background: transparent; overflow: hidden; }</style>
    </head>
    <body data-board="#{Renderer.escape(path)}" data-every="#{every}">
    <div id="precious-standing">#{board}</div>
    <script>
    (function () {
      var d = document.body.dataset;
      var box = document.getElementById("precious-standing");
      function refresh() {
        fetch(d.board + location.search, { cache: "no-store" })
          .then(function (r) { if (r.ok) return r.text(); throw new Error(r.status); })
          .then(function (html) { box.innerHTML = html; })
          .catch(function () {})   // keep the last board if the server is away
          .then(function () { setTimeout(refresh, parseInt(d.every, 10) * 1000); });
      }
      setTimeout(refresh, parseInt(d.every, 10) * 1000);
    })();
    </script>
    </body>
    </html>
    """
  end
end
