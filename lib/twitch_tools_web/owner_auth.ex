defmodule TwitchToolsWeb.OwnerAuth do
  @moduledoc """
  LiveView counterpart of `TwitchToolsWeb.Plugs.RequireOwner`: the plug only
  covers the first page load, this also checks the LiveView connection.
  """
  import Phoenix.LiveView, only: [redirect: 2]

  alias TwitchToolsWeb.Plugs.RequireOwner

  def on_mount(:default, _params, session, socket) do
    if RequireOwner.allowed?(session["user_id"]) do
      {:cont, socket}
    else
      {:halt, redirect(socket, to: "/oauth2/authorize")}
    end
  end
end
