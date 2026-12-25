defmodule TwitchToolsWeb.GameHTML do
  use TwitchToolsWeb, :html

  embed_templates "game_html/*"

  attr :fields, :list, required: true
  attr :settings, :map, required: true

  def settings_fields(assigns) do
    ~H"""
    <%= for {name, label, type} <- @fields do %>
      <.input
        type={input_type(type)}
        id={"settings_#{name}"}
        name={"settings[#{name}]"}
        label={label}
        value={@settings[name]}
        rows={if type == :lines, do: 6}
      />
    <% end %>
    """
  end

  defp input_type(:boolean), do: "checkbox"
  defp input_type(:integer), do: "number"
  defp input_type(:string), do: "text"
  defp input_type(_text_or_lines), do: "textarea"
end
