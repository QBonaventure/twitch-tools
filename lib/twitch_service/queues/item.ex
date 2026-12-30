defmodule TwitchService.Queues.Item do
  @moduledoc """
  What a kind of queue item must provide. An item is a GenServer, started when
  its turn comes and finished when it stops:

      defmodule MyAlert do
        use TwitchService.Queues.Item

        @impl TwitchService.Queues.Item
        def title(payload, count), do: "\#{payload["user"]} x\#{count}"

        @impl true
        def init(job), do: {:ok, job, {:continue, :run}}

        @impl true
        def handle_continue(:run, job) do
          # ... do the work ...
          {:stop, :normal, job}
        end
      end

  `job` is `%{id: ..., payload: ..., count: ...}`. Stop with `:normal` when done,
  or with `fail("why")` as the reason. On skip or time limit the process is
  shut down: trap exits and use `terminate/2` if something must be undone.

  Register new types under `:queue_items` in the application config (see
  `TwitchService.Queues.types/0`). Payloads are saved as JSON, so their keys
  are strings.
  """

  @type payload :: %{optional(String.t()) => term()}

  @callback start_link(job :: map()) :: GenServer.on_start()
  @doc "Text shown on the dashboard. `count` is how many items were grouped."
  @callback title(payload(), count :: pos_integer()) :: String.t()
  @doc "Checks a payload before it is queued."
  @callback validate(payload()) :: :ok | {:error, String.t()}
  @doc "Waiting items of one type with the same key are grouped. nil: never."
  @callback group_key(payload()) :: String.t() | nil
  @doc "Combines the payload of a waiting item with the one joining it."
  @callback merge(waiting :: payload(), new :: payload()) :: payload()

  defmacro __using__(_opts) do
    quote do
      use GenServer, restart: :temporary, shutdown: 2_000

      @behaviour TwitchService.Queues.Item
      import TwitchService.Queues.Item, only: [fail: 1]

      @impl TwitchService.Queues.Item
      def start_link(job), do: GenServer.start_link(__MODULE__, job)

      @impl TwitchService.Queues.Item
      def validate(_payload), do: :ok

      @impl TwitchService.Queues.Item
      def group_key(_payload), do: nil

      @impl TwitchService.Queues.Item
      def merge(waiting, _new), do: waiting

      defoverridable start_link: 1, validate: 1, group_key: 1, merge: 2
    end
  end

  @doc "The stop reason of an item that could not do its work."
  def fail(message), do: {:shutdown, {:failed, message}}
end
