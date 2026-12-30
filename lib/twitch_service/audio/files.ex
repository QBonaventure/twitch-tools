defmodule TwitchService.Audio.Files do
  @moduledoc """
  Finds local sound files.

  Relative names are looked up in the sounds folder (`priv/sounds`, or the
  `SOUNDS_DIR` environment variable) and cannot leave it, so they are safe to
  build from outside input. Absolute paths are used as they are: never pass one
  that comes from a viewer. Under WSL, Windows paths like `C:\\...` work too.
  """
  alias TwitchService.Audio.Player

  # no playlist formats: the player would follow the links inside them
  @extensions ~w(.aac .flac .m4a .mp3 .ogg .opus .wav .wma)

  def dir do
    Application.get_env(:twitch_tools, TwitchService.Audio, [])[:sounds_dir] ||
      Application.app_dir(:twitch_tools, "priv/sounds")
  end

  def resolve(name) when is_binary(name) do
    with {:ok, path} <- expand(name),
         true <- File.regular?(path) || {:error, :file_not_found},
         true <- supported?(path) || {:error, :unsupported_file} do
      {:ok, path}
    end
  end

  def resolve(_name), do: {:error, :file_not_found}

  defp supported?(path), do: String.downcase(Path.extname(path)) in @extensions

  defp expand(name) do
    cond do
      windows_path?(name) and Player.wsl?() ->
        Player.wslpath("-u", name)

      Path.type(name) == :absolute ->
        {:ok, name}

      true ->
        case Path.safe_relative(name) do
          {:ok, relative} -> {:ok, Path.join(dir(), relative)}
          :error -> {:error, :file_not_found}
        end
    end
  end

  defp windows_path?(name), do: name =~ ~r/^[a-zA-Z]:[\\\/]/
end
