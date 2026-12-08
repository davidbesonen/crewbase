class Shared::SignInPanelComponent < ApplicationComponent
  renders_one :google_button

  def initialize(resource:, resource_name:, rememberable:, recoverable:, registerable:)
    @resource, @resource_name = resource, resource_name
    @rememberable, @recoverable, @registerable = rememberable, recoverable, registerable
  end
end
