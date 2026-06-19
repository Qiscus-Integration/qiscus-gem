class AppcenterController < ApplicationController
  skip_before_action :verify_authenticity_token, only: [:register, :status, :unregister]

  # Activate the addon for an app (called by Qiscus AppCenter).
  def register
    decoded = decode_jwt(request.headers["Authorization"])
    code = decoded && decoded["app_code"]&.downcase
    return render(json: { message: "Invalid JWT Signature", status: 401 }, status: 401) unless code

    token    = params[:admin_token]
    email    = params[:admin_email]
    app_code = params[:app_code]&.downcase
    secret   = params[:app_secret]
    name     = params[:app_name]

    unless token.present? && email.present? && app_code.present? && secret.present? && name.present? && code == app_code
      return render(json: { message: "Failed to activate AddOn or AddOn already exist." }, status: 404)
    end

    if Omnichannel.exists?(code: app_code)
      return render(json: { message: "Omnichannel exist", status: 200 }, status: 200)
    end

    omni = Omnichannel.new(code: app_code, secret: secret, admin_token_long: token, admin_email: email)
    if omni.save
      render(json: { message: "AddOn is activated", status: 200 }, status: 200)
    else
      render(json: { message: "Omnichannel account error" }, status: 422)
    end
  end

  # Health/ping from AppCenter.
  def status
    render(json: { message: "ok" })
  end

  # SSO entry into the iframe: log the app in via JWT in the path.
  def setting
    decoded = decode_jwt(params[:jwt])
    return render(json: { message: "Invalid JWT Signature", status: 401 }, status: 401) unless decoded

    omni = Omnichannel.find_by(code: decoded["app_code"]&.downcase)
    return render(json: { message: "App Not Found", status: 404 }, status: 404) unless omni

    session[:current_app] = omni.id
    redirect_to root_path
  end

  # Deactivate the addon (called on uninstall).
  def unregister
    decoded = decode_jwt(request.headers["Authorization"])
    code = decoded && decoded["app_code"]&.downcase
    return render(json: { message: "Invalid JWT Signature", status: 401 }, status: 401) unless code

    Omnichannel.find_by(code: code)&.destroy
    render(json: { message: "AddOn deactivated", status: 200 }, status: 200)
  end
end
