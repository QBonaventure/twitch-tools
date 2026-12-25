defmodule TwitchService.Helix.Data.User do
  defstruct [
    :id,
    :login,
    :display_name,
    :type,
    :broadcaster_type,
    :description,
    :profile_image_url,
    :offline_image_url,
    :email,
    :created_at
  ]

  def from_map(map) do
    %__MODULE__{
      id: map["id"],
      login: map["login"],
      display_name: map["display_name"],
      type: map["type"],
      broadcaster_type: map["broadcaster_type"],
      description: map["description"],
      profile_image_url: map["profile_image_url"],
      offline_image_url: map["offline_image_url"],
      email: map["email"],
      created_at: map["created_at"]
    }
  end
end
