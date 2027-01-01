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

  `@editing` tells whether the layout is unlocked: show controls that change
  how the box is set up only then.
  """

  @doc "`id` is saved in layouts: do not change it."
  @callback box() :: %{id: String.t(), name: String.t()}

  defmacro __using__(_opts) do
    quote do
      use TwitchToolsWeb, :live_view
      @behaviour TwitchToolsWeb.Box
      on_mount TwitchToolsWeb.Box
    end
  end

  @doc false
  # follows the lock of the dashboard the box is in
  def on_mount(:default, _params, session, socket) do
    if Phoenix.LiveView.connected?(socket) && session["dashboard"],
      do: Phoenix.PubSub.subscribe(TwitchTools.PubSub, session["dashboard"])

    socket =
      socket
      |> Phoenix.Component.assign(editing: session["editing"] == true)
      |> Phoenix.LiveView.attach_hook(:editing, :handle_info, fn
        {:dashboard_editing, editing}, socket ->
          {:halt, Phoenix.Component.assign(socket, editing: editing)}

        _other, socket ->
          {:cont, socket}
      end)

    {:cont, socket}
  end
end
