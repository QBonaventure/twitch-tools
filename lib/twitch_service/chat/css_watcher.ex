defmodule TwitchService.Chat.CssWatcher do
  @moduledoc """
  Watches the overlay stylesheet and tells every open overlay to reload it
  when its content changes.

  The file defaults to `priv/overlay/chat.css` of your app. Override it with

      config :twitch_tools, :overlay_css, "/absolute/path/to/chat.css"

  Add `TwitchService.Chat.CssWatcher` to your supervision tree after
  `TwitchService.Chat.Live`.
  """
  use GenServer

  alias TwitchService.Chat.Live

  @interval 500

  def start_link(_opts), do: GenServer.start_link(__MODULE__, nil, name: __MODULE__)

  @doc "Absolute path of the stylesheet."
  def path do
    app = Application.get_application(__MODULE__) || :twitch_tools

    case Application.get_env(app, :overlay_css) do
      path when is_binary(path) ->
        path

      _ ->
        priv =
          case :code.priv_dir(app) do
            {:error, _} -> "priv"
            dir -> to_string(dir)
          end

        Path.join(priv, "overlay/chat.css")
    end
  end

  @doc "Folder holding the optional named styles (`?style=name`)."
  def styles_dir, do: Path.join(Path.dirname(path()), "styles")

  @doc """
  CSS to serve: the base file, followed by `styles/<style>.css` when a valid
  style name is given. The style only needs to contain the differences.
  """
  def read(style) do
    read_file(path()) <> "\n" <> read_file(style_path(style))
  end

  # Only letters, digits, "-" and "_" are accepted, so a name can never
  # point outside the styles folder.
  defp style_path(style) when is_binary(style) do
    if Regex.match?(~r/\A[a-zA-Z0-9_-]{1,40}\z/, style),
      do: Path.join(styles_dir(), style <> ".css"),
      else: nil
  end

  defp style_path(_), do: nil

  defp read_file(nil), do: ""

  defp read_file(file) do
    case File.read(file) do
      {:ok, content} -> content
      _ -> ""
    end
  end

  @doc "A value that changes whenever the base file or any style changes."
  def version do
    files = [path() | Enum.sort(Path.wildcard(Path.join(styles_dir(), "*.css")))]
    :erlang.phash2(Enum.map(files, &read_file/1))
  end

  @impl true
  def init(_) do
    schedule()
    {:ok, version()}
  end

  @impl true
  def handle_info(:check, last) do
    current = version()
    if current != last, do: Live.broadcast_css(current)
    schedule()
    {:noreply, current}
  end

  defp schedule, do: Process.send_after(self(), :check, @interval)
end
