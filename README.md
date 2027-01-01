# TwitchTools

To start your Phoenix server:

* Run `mix setup` to install and setup dependencies
* Start Phoenix endpoint with `mix phx.server` or inside IEx with `iex -S mix phx.server`

Now you can visit [`localhost:4000`](http://localhost:4000) from your browser.

Ready to run in production? Please [check our deployment guides](https://phoenix.hexdocs.pm/deployment.html).

## Learn more

* Official website: https://www.phoenixframework.org/
* Guides: https://phoenix.hexdocs.pm/overview.html
* Docs: https://phoenix.hexdocs.pm
* Forum: https://elixirforum.com/c/phoenix-forum
* Source: https://github.com/phoenixframework/phoenix

## Sounds

Needs [mpv](https://mpv.io/installation/). When the app runs in WSL, install mpv
on Windows and make `mpv.com` reachable from the `PATH` (or set `MPV_PATH`).

Enable and name the outputs on [`/dashboard/audio`](http://localhost:4000/dashboard/audio),
put sound files in `priv/sounds` (or set `SOUNDS_DIR`), then:

    TwitchService.Audio.play("airhorn.mp3", "to stream only", 80)

## Queues

Alerts, sounds and effects wait their turn in queues, set up and watched on
[`/dashboard/queues`](http://localhost:4000/dashboard/queues).

    TwitchService.Queues.add("Main", "sound", %{"file" => "raid.mp3", "output" => "stream"})

Each item runs as its own GenServer. To add a kind of item, see
`TwitchService.Queues.Item`.

## Connections

OBS, and later other services and devices, are set up on
[`/dashboard/connections`](http://localhost:4000/dashboard/connections). In OBS,
enable the server in Tools > WebSocket Server Settings.

Each one is a plugin: a folder under `lib/plugins/` and an entry in
`config :twitch_tools, :plugins`. See `TwitchService.Plugins.Plugin`.

## Live dashboard

`/dashboard/live` is the screen to use while streaming: split it, resize it and
choose boxes in "Edit layout". Follows, subs, cheers and raids need the Twitch
permissions to be granted again (`/oauth2/authorize`).

A plugin adds boxes with `boxes/0`, see `TwitchToolsWeb.Box`.
