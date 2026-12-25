defmodule TwitchService.Games.Game do
  @moduledoc """
  The contract of a game. To add one: implement this behaviour and list the
  module in `TwitchService.Games.modules/0`. Removing it from the list removes
  the game. The core (`TwitchService.Games.Server`) handles the reward, refunds,
  live status, settings and the on/off switch.

  Every game currently has a channel point reward. `ctx` is
  `%{live: true | false | nil, settings: map, test?: boolean}`.
  """

  @type state :: term()
  @type ctx :: map()

  @doc "`:key` (stable id), `:name`, `:enabled` (default)."
  @callback meta() :: %{key: String.t(), name: String.t(), enabled: boolean()}

  @doc "Defaults for the common settings and for `fields/0`."
  @callback defaults() :: map()

  @doc "Game specific settings: `{key, label, :integer | :text | :lines}`."
  @callback fields() :: [{atom(), String.t(), atom()}]

  @doc "Extra validation of the game specific settings."
  @callback validate(map()) :: :ok | {:error, String.t()}

  @callback init(map()) :: state()

  @doc "`:cost`, `:prompt` and `:paused` of the reward, as of now."
  @callback reward(state(), ctx()) :: %{cost: pos_integer(), prompt: String.t(), paused: boolean()}

  @doc "Whether this redemption can be taken. `:refund` gives the points back."
  @callback check(map(), state(), ctx()) :: :ok | :refund

  @doc "The redemption is paid. Returns a short outcome for the history."
  @callback redeemed(map(), state(), ctx()) :: {state(), String.t()}

  @doc "Time passed (only called while the game is enabled)."
  @callback tick(non_neg_integer(), state(), ctx()) :: state()

  @doc "Chat commands (without the `!`)."
  @callback commands() :: [String.t()]
  @callback command(map()) :: any()

  @doc "Effects other games may trigger. `:instant` is permanent, `:temporary` expires."
  @callback effects() :: %{String.t() => :instant | :temporary}

  @doc "Applies an `:instant` effect to a viewer (`%{id:, login:, name:}`)."
  @callback apply_effect(String.t(), integer(), map(), state()) :: state()

  @doc "Buttons of the game's dashboard page: `{name, label}`."
  @callback actions() :: [{String.t(), String.t()}]
  @callback action(String.t(), state(), ctx()) :: state()

  @doc "Public information for overlays."
  @callback info(state()) :: map()

  defmacro __using__(_) do
    quote do
      @behaviour TwitchService.Games.Game

      def fields, do: []
      def validate(_settings), do: :ok
      def tick(_elapsed, state, _ctx), do: state
      def commands, do: []
      def command(_msg), do: :ok
      def effects, do: %{}
      def apply_effect(_name, _amount, _viewer, state), do: state
      def actions, do: []
      def action(_name, state, _ctx), do: state
      def info(_state), do: %{}

      defoverridable fields: 0,
                     validate: 1,
                     tick: 3,
                     commands: 0,
                     command: 1,
                     effects: 0,
                     apply_effect: 4,
                     actions: 0,
                     action: 3,
                     info: 1
    end
  end
end
