# Be sure to restart your server when you modify this file.

# Define an application-wide content security policy.
# See the Securing Rails Applications Guide for more information:
# https://guides.rubyonrails.org/security.html#content-security-policy-header
#
# The browser refuses to run or load anything not allowed here. Even if an
# attacker manages to inject a <script> into a page, it will not execute.
Rails.application.configure do
  config.content_security_policy do |policy|
    policy.default_src :self
    policy.font_src    :self, :data
    policy.img_src     :self, :data
    policy.object_src  :none
    policy.script_src  :self
    policy.style_src   :self
    # Fetch requests and the Action Cable WebSocket go to our own origin only.
    policy.connect_src :self
    # Nobody may embed Listo in a frame (clickjacking).
    policy.frame_ancestors :none
    policy.base_uri    :self
    policy.form_action :self
  end

  # Generate session nonces for permitted importmap, inline scripts, and inline styles.
  # The import map is an inline <script>, and Turbo's progress bar adds an inline
  # <style>; both carry this nonce, so no 'unsafe-inline' is needed.
  config.content_security_policy_nonce_generator = ->(_request) { SecureRandom.base64(16) }
  config.content_security_policy_nonce_directives = %w[script-src style-src]

  # Report violations without enforcing the policy.
  # config.content_security_policy_report_only = true
end
