defmodule TwitchToolsWeb.GameController do
  use TwitchToolsWeb, :controller

  alias TwitchService.{Games, OAuth, TokenStore}
  alias TwitchService.Games.Server

  plug :fetch_game when action in [:show, :update, :toggle, :run_action]

  def index(conn, _params) do
    games =
      for module <- Games.modules() do
        Map.merge(module.meta(), Server.status(module.meta().key))
      end

    render(conn, :index, games: games, missing_scopes: missing_scopes())
  end

  def show(conn, _params), do: render_game(conn, Games.settings(conn.assigns.game))

  def update(conn, params) do
    module = conn.assigns.game
    values = params["settings"] || %{}

    case Games.save_settings(module, values) do
      :ok ->
        conn |> put_flash(:info, "Saved.") |> redirect(to: path(module))

      {:error, message} ->
        # show what was typed, so that nothing is lost
        typed =
          Map.new(Games.settings(module), fn {name, value} ->
            {name, Map.get(values, Atom.to_string(name), value)}
          end)

        conn |> put_flash(:error, message) |> render_game(typed)
    end
  end

  def toggle(conn, %{"enabled" => enabled}) do
    Games.set_enabled(conn.assigns.game.meta().key, enabled == "true")
    redirect(conn, to: ~p"/dashboard")
  end

  def run_action(conn, %{"action" => name}) do
    module = conn.assigns.game

    if List.keymember?(module.actions(), name, 0) do
      Server.action(module.meta().key, name)
      conn |> put_flash(:info, "Done.") |> redirect(to: path(module))
    else
      conn |> put_flash(:error, "Unknown action.") |> redirect(to: path(module))
    end
  end

  defp fetch_game(conn, _opts) do
    case Games.module(conn.params["key"]) do
      nil -> conn |> put_status(:not_found) |> text("Unknown game") |> halt()
      module -> assign(conn, :game, module)
    end
  end

  defp render_game(conn, settings) do
    module = conn.assigns.game
    key = module.meta().key

    render(conn, :show,
      meta: module.meta(),
      status: Server.status(key),
      settings: settings,
      common_fields: Games.common_fields(),
      fields: module.fields(),
      actions: module.actions(),
      viewers: Games.viewers(key),
      history: Games.recent(key)
    )
  end

  defp path(module), do: ~p"/dashboard/games/#{module.meta().key}"

  defp missing_scopes do
    case TokenStore.get(OAuth.config()[:broadcaster_id]) do
      {:ok, token} -> OAuth.Scopes.missing(token.scopes)
      :error -> OAuth.Scopes.required()
    end
  end
end
