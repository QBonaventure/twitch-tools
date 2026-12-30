defmodule TwitchService.Queues.Items.Timer do
  @moduledoc """
  Test item: does nothing for `"seconds"`. Items with the same `"group"` text
  are grouped.
  """
  use TwitchService.Queues.Item

  @impl TwitchService.Queues.Item
  def title(payload, count) do
    label = blank(payload["label"]) || "Test"
    if count > 1, do: "#{label} ×#{count}", else: label
  end

  @impl TwitchService.Queues.Item
  def validate(%{"seconds" => s}) when is_number(s) and s >= 0, do: :ok
  def validate(_payload), do: {:error, "seconds must be a positive number"}

  @impl TwitchService.Queues.Item
  def group_key(payload), do: blank(payload["group"])

  defp blank(text) when text in [nil, ""], do: nil
  defp blank(text), do: text

  @impl true
  def init(job) do
    Process.send_after(self(), :done, round(job.payload["seconds"] * 1000))
    {:ok, job}
  end

  @impl true
  def handle_info(:done, job), do: {:stop, :normal, job}
end
