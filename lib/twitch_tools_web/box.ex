defmodule TwitchToolsWeb.Box do
  @moduledoc """
  A box of the live dashboard. Each is its own LiveView process, so one that
  crashes restarts alone.

      defmodule MyBox do
        use TwitchToolsWeb.Box

        @impl TwitchToolsWeb.Box
        def box, do: %{id: "my_box", name: "My box"}

        @impl true
        def mount(_params, session, socket), do: {:ok, socket}

        @impl true
        def render(assigns), do: ~H"<p>Hello</p>"
      end

  For a plugin's box, `session["connection"]` is the id of the connection chosen
  in edit mode (nil if none).
  """

  @doc "`id` is saved in layouts: do not change it."
  @callback box() :: %{id: String.t(), name: String.t()}

  defmacro __using__(_opts) do
    quote do
      use TwitchToolsWeb, :live_view
      @behaviour TwitchToolsWeb.Box
    end
  end
end
