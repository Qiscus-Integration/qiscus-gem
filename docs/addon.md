# Qiscus Omnichannel Addon Generator

`rails g qiscus:addon` scaffolds everything needed to turn a Rails app into a
Qiscus Omnichannel addon. The generated code belongs to your app — edit it freely.

## What it creates

| File | Purpose |
|------|---------|
| `app/models/omnichannel.rb` | Stores per-app credentials; `#client` returns a configured `Qiscus::Omnichannel::Client`. |
| `db/migrate/<ts>_create_omnichannels.rb` | `omnichannels` table (code unique, secret, admin_token_long, admin_email). |
| `app/controllers/appcenter_controller.rb` | AppCenter lifecycle: `register`, `status`, `setting`, `unregister`. |
| `app/controllers/concerns/qiscus/addon_authentication.rb` | `authenticate_user`, `current_app_client`, `logout`, JWT decode. |
| `config/initializers/qiscus_addon.rb` | `Qiscus::Addon.configure` — `jwt_secret`, `base_url`. |

It also injects into:

- `config/routes.rb` — the `/appcenter/*` routes and `/logout`.
- `config/application.rb` — `X-Frame-Options: ALLOWALL` and a cross-site session
  cookie (`SameSite=None; Secure` in production), required for the addon to run
  inside the Qiscus iframe.
- `app/controllers/application_controller.rb` — `include Qiscus::AddonAuthentication`.

## AppCenter endpoints

| Endpoint | When |
|----------|------|
| `POST /appcenter/register` | Addon installed/activated (JWT in `Authorization`). |
| `POST /appcenter/status` | Health ping. |
| `GET /appcenter/setting/*jwt` | User opens the addon iframe (JWT in path → session login). |
| `POST /appcenter/unregister` | Addon uninstalled (cleans up the `Omnichannel` record). |

## Configuration

```ruby
# config/initializers/qiscus_addon.rb
Qiscus::Addon.configure do |c|
  c.jwt_secret = ENV["QISCUS_ADDON_JWT"]   # HS256 secret shared with AppCenter
  c.base_url   = ENV.fetch("QISCUS_BASE_URL", "https://multichannel-api.qiscus.com")
end
```

## Using the API

Gate controllers that need a logged-in app, then call the client:

```ruby
class TicketsController < ApplicationController
  before_action :authenticate_user

  def resolve
    @current_app.client.room.resolved(params[:room_id], "handled")
  end
end
```

`@current_app.client` is a `Qiscus::Omnichannel::Client` — see the main README
for the full resource list.

## Customizing

Everything is plain generated code. To change behavior, edit the generated files
directly (e.g. add `audited` to the model, change the session key, add views).
