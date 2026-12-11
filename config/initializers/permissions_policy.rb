# Turn off browser features Listo never uses, so that injected code
# (or a compromised third-party script) cannot use them either.
Rails.application.config.permissions_policy do |policy|
  policy.camera      :none
  policy.microphone  :none
  policy.geolocation :none
  policy.usb         :none
  policy.payment     :none
  policy.fullscreen  :self
end
