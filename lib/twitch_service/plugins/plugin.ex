defmodule TwitchService.Plugins.Plugin do
  @moduledoc """
  What a plugin (a service or device the app can drive) must provide. A plugin
  lives in its own folder under `lib/plugins/` and is listed in
  `config :twitch_tools, plugins: [...]`. To remove one, delete both.

  The app takes care of saving the connections, supervising them, reconnecting,
  the dashboard page and running actions from queues.

  ## The client process

  `start_client/2` starts a process linked to the caller. It must

    * send `{:plugin_connected, self()}` to `owner` once it can be used
    * optionally send `{:plugin_event, self(), name, data}` for things happening
      on the other side
    * before stopping, send `{:plugin_down, self(), reason_text}` if it can
  """

  @type config :: %{optional(String.t()) => term()}
  @type params :: %{optional(String.t()) => term()}

  @typedoc "`:password` fields are saved encrypted."
  @type config_field :: %{
          required(:key) => String.t(),
          required(:label) => String.t(),
          required(:type) => :text | :number | :password,
          optional(:default) => term(),
          optional(:help) => String.t(),
          optional(:required) => boolean()
        }

  @typedoc "A `:choice` takes its values from `c:options/2`."
  @type action :: %{
          id: String.t(),
          label: String.t(),
          fields: [%{key: String.t(), label: String.t(), type: :choice | :boolean}]
        }

  @doc "Short stable identifier, such as \"obs\"."
  @callback id() :: String.t()
  @callback name() :: String.t()
  @callback config_fields() :: [config_field()]
  @callback actions() :: [action()]
  @callback start_client(config(), owner :: pid()) :: {:ok, pid()} | {:error, term()}

  @doc """
  Runs an action. Returns how to put things back as they were, as
  `{action_id, params}`, or nil if there is nothing to restore.
  """
  @callback perform(client :: pid(), action_id :: String.t(), params()) ::
              {:ok, {String.t(), params()} | nil} | {:error, String.t()}

  @doc "Values offered for the `:choice` fields, given what is already chosen."
  @callback options(client :: pid(), action_id :: String.t(), params()) ::
              %{optional(String.t()) => [String.t()]}

  @doc "Boxes this plugin offers to the live dashboard, see `TwitchToolsWeb.Box`."
  @callback boxes() :: [module()]
  @optional_callbacks boxes: 0
end
