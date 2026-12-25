defmodule TwitchService.Chat.Renderer do
  @moduledoc """
  Renders stored chat messages to HTML strings.

  The markup only carries CSS classes and `data-` attributes, so most visual
  changes are pure CSS (see `default_css/1`). Behaviour is customized with
  options, and the three hooks below can replace any part of the output.

  Options (all optional):

    * `:prefix`           - CSS class prefix, default "chat" -> `chat-message`
    * `:show_badges`      - default true
    * `:show_timestamp`   - default false
    * `:show_color`       - use the chatter's name color, default true
    * `:show_replies`     - show the quoted parent message, default true
    * `:animated_emotes`  - use animated emotes when available, default true
    * `:emote_scale`      - "1.0" | "2.0" | "3.0", default "2.0"
    * `:emote_theme`      - "dark" | "light", default "dark"
    * `:timestamp_format` - fn DateTime -> string (convert time zones here)

  Hooks:

    * `:badge_url`       - fn (set_id, id) -> url | nil, to show badge images
    * `:render_fragment` - fn (fragment, opts) -> iodata | nil; return nil to
                           fall back to the default rendering of that fragment
    * `:wrap`            - fn (message_iodata, message, opts) -> iodata, to
                           wrap or replace the whole message element

  In Phoenix, mark the result as safe with `Phoenix.HTML.raw/1`.
  """

  @emote_base "https://static-cdn.jtvnw.net/emoticons/v2"

  def defaults do
    [
      prefix: "chat",
      show_badges: true,
      show_timestamp: false,
      show_color: true,
      show_replies: true,
      animated_emotes: true,
      emote_scale: "2.0",
      emote_theme: "dark",
      timestamp_format: &default_timestamp/1,
      badge_url: nil,
      render_fragment: nil,
      wrap: nil
    ]
  end

  def default_timestamp(%DateTime{} = dt), do: Calendar.strftime(dt, "%H:%M")

  ## Public API

  @doc "Renders a list of messages inside a `<div class=\"chat-log\">`."
  def render_log(messages, opts \\ []) do
    opts = Keyword.merge(defaults(), opts)
    items = Enum.map(messages, &message_iodata(&1, opts))
    IO.iodata_to_binary([~s(<div class="), cls(opts, "log"), ~s(">), items, "</div>"])
  end

  @doc "Renders a single message."
  def render_message(message, opts \\ []) do
    opts = Keyword.merge(defaults(), opts)
    IO.iodata_to_binary(message_iodata(message, opts))
  end

  @doc "HTML-escapes text. Used on every piece of user-provided content."
  def escape(nil), do: ""

  def escape(text) do
    String.replace(to_string(text), ["&", "<", ">", "\"", "'"], fn
      "&" -> "&amp;"
      "<" -> "&lt;"
      ">" -> "&gt;"
      "\"" -> "&quot;"
      "'" -> "&#39;"
    end)
  end

  ## Message

  defp message_iodata(m, opts) do
    color = case m.color do
      nil -> "#FFF"
      _ -> m.color
    end

    html = [
      ~s(<div class="),
      message_classes(m, opts),
      ~s(" data-message-id="),
      escape(m.twitch_message_id),
      ~s(" data-user-id="),
      escape(m.chatter_id),
      ~s(" data-type="),
      escape(m.message_type),
      ~s(" style="border-color: #{color}; background-color: #{color}20),
      ~s(">),
      reply(m, opts),
      timestamp(m, opts),
      badges(m, opts),
      user(m, opts),
      body(m, opts),
      "</div>"
    ]

    case opts[:wrap] do
      nil -> html
      fun -> fun.(html, m, opts)
    end
  end

  defp message_classes(m, opts) do
    roles = for %{"set_id" => set} <- m.badges || [], do: cls(opts, "message--" <> slug(set))

    [cls(opts, "message"), cls(opts, "type-" <> slug(m.message_type)) | roles]
    |> Enum.join(" ")
  end

  defp timestamp(%{received_at: %DateTime{} = dt}, opts) do
    if opts[:show_timestamp] do
      [
        ~s(<time class="),
        cls(opts, "time"),
        ~s(" datetime="),
        DateTime.to_iso8601(dt),
        ~s(">),
        escape(opts[:timestamp_format].(dt)),
        "</time> "
      ]
    else
      []
    end
  end

  defp timestamp(_m, _opts), do: []

  defp badges(%{badges: [_ | _] = list}, opts) do
    if opts[:show_badges] do
      [~s(<span class="), cls(opts, "badges"), ~s(">), Enum.map(list, &badge(&1, opts)), "</span> "]
    else
      []
    end
  end

  defp badges(_m, _opts), do: []

  defp badge(%{"set_id" => set, "id" => id}, opts) do
    classes = Enum.join([cls(opts, "badge"), cls(opts, "badge--" <> slug(set))], " ")
    url = if fun = opts[:badge_url], do: fun.(set, id)

    if url do
      [~s(<img class="), classes, ~s(" src="), escape(url), ~s(" alt="), escape(set),
       ~s(" title="), escape(set), ~s(">)]
    else
      [~s(<span class="), classes, ~s(" title="), escape(set), ~s("></span>)]
    end
  end

  defp badge(_other, _opts), do: []

  defp user(m, opts) do
    style =
      if opts[:show_color] && valid_color?(m.color),
        do: [~s( style="background-color:), m.color, ~s(")],
        else: []

    [
      ~s(<span class="), cls(opts, "user"), ~s(" data-login="), escape(m.chatter_login), ~s(") ,
      style,
      ~s(>),
      escape(m.chatter_name),
      ~s(</span>)
    ]
  end

  defp body(m, opts) do
    inner =
      case m.fragments do
        [_ | _] = fragments -> Enum.map(fragments, &fragment(&1, opts))
        _ -> escape(m.text)
      end

    [~s(<span class="), cls(opts, "text"), ~s(">), inner, "</span>"]
  end

  defp reply(%{reply: %{} = r}, opts) when map_size(r) > 0 do
    if opts[:show_replies] do
      [
        ~s(<div class="),
        cls(opts, "reply"),
        ~s("><span class="),
        cls(opts, "reply-user"),
        ~s(">@),
        escape(r["parent_user_name"]),
        ~s(</span> <span class="),
        cls(opts, "reply-text"),
        ~s(">),
        escape(r["parent_message_body"]),
        "</span></div>"
      ]
    else
      []
    end
  end

  defp reply(_m, _opts), do: []

  ## Fragments

  defp fragment(f, opts) do
    custom = if hook = opts[:render_fragment], do: hook.(f, opts)
    if custom != nil, do: custom, else: default_fragment(f, opts)
  end

  defp default_fragment(%{"type" => "emote", "emote" => %{"id" => id} = e} = f, opts) do
    format = if opts[:animated_emotes] and "animated" in (e["format"] || []), do: "animated", else: "static"

    url =
      Enum.join(
        [@emote_base, slug(id), format, slug(opts[:emote_theme]), opts[:emote_scale]],
        "/"
      )

    [~s(<img class="), cls(opts, "emote"), ~s(" src="), escape(url), ~s(" alt="), escape(f["text"]),
     ~s(" title="), escape(f["text"]), ~s(" loading="lazy">)]
  end

  defp default_fragment(%{"type" => "mention"} = f, opts) do
    mention = f["mention"] || %{}

    [~s(<span class="), cls(opts, "mention"), ~s(" data-user-id="), escape(mention["user_id"]),
     ~s(">), escape(f["text"]), "</span>"]
  end

  defp default_fragment(%{"type" => "cheermote"} = f, opts) do
    cheer = f["cheermote"] || %{}

    [~s(<span class="), cls(opts, "cheermote"), ~s(" data-bits="), escape(cheer["bits"]),
     ~s(" data-tier="), escape(cheer["tier"]), ~s(">), escape(f["text"]), "</span>"]
  end

  defp default_fragment(f, _opts), do: escape(f["text"])

  ## Helpers

  defp cls(opts, name), do: slug(opts[:prefix]) <> "-" <> name

  # Keeps only characters that are safe in a class name or URL path segment.
  defp slug(value), do: value |> to_string() |> String.replace(~r/[^a-zA-Z0-9_.-]/, "")

  defp valid_color?(color) when is_binary(color), do: Regex.match?(~r/\A#[0-9A-Fa-f]{6}\z/, color)
  defp valid_color?(_), do: false

  @doc "A small starter stylesheet. Copy it and change it, or ignore it."
  def default_css(prefix \\ "chat") do
    """
    .#{prefix}-log { font: 14px/1.45 system-ui, sans-serif; }
    .#{prefix}-message { padding: 2px 0; word-wrap: break-word; }
    .#{prefix}-time { opacity: .5; font-size: .85em; margin-right: .35em; }
    .#{prefix}-badge { height: 1em; width: 1em; vertical-align: middle; margin-right: .2em; }
    .#{prefix}-user { font-weight: 700; }
    .#{prefix}-emote { height: 1.5em; vertical-align: middle; }
    .#{prefix}-mention { font-weight: 600; }
    .#{prefix}-cheermote { font-weight: 700; }
    .#{prefix}-reply { font-size: .85em; opacity: .65; }
    """
  end
end
