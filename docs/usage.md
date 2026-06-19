# Qiscus Omnichannel — Panduan Penggunaan

Client Ruby tanpa dependency (cuma `net/http` + `json` dari stdlib) untuk Qiscus
Omnichannel / Qismo HTTP API.

- [1. Setup di project](#1-setup-di-project)
- [2. Konfigurasi global (opsional)](#2-konfigurasi-global-opsional)
- [3. Membuat client](#3-membuat-client)
- [4. Bentuk return value & error handling](#4-bentuk-return-value--error-handling)
- [5. Room](#5-room)
- [6. Comment](#6-comment)
- [7. Agent](#7-agent)
- [8. Bot](#8-bot)
- [9. WhatsApp & Broadcast](#9-whatsapp--broadcast)
- [10. Contact, Channel, Config, SDK](#10-contact-channel-config-sdk)
- [11. Use case: custom agent allocation](#11-use-case-custom-agent-allocation)
- [12. Daftar method yang sering dipakai](#12-daftar-method-yang-sering-dipakai)

---

## 1. Setup di project

Gem ini belum di-publish ke RubyGems, jadi pasang dari git.

```ruby
# Gemfile
gem "qiscus", git: "https://github.com/<org>/qiscus.git"
```

```bash
bundle install
```

```ruby
require "qiscus" # otomatis kalau pakai Bundler.require / Rails
```

Kredensial yang dibutuhkan (ambil dari dashboard Qiscus → Settings):

| Field         | Wajib? | Dipakai untuk                                              |
|---------------|--------|-----------------------------------------------------------|
| `app_code`    | ✅      | Semua request (App ID)                                    |
| `app_secret`  | ✅      | Semua request, plus mode bot & SDK                        |
| `admin_token` | opsional | Endpoint admin (lihat `mode: :admin` di tabel method)  |

> **Jangan hardcode secret.** Simpan di ENV / credentials, bukan di source code.

---

## 2. Konfigurasi global (opsional)

Default sudah menunjuk ke production Qiscus, jadi blok ini cuma perlu kalau mau
ganti host atau pasang logger.

```ruby
Qiscus::Omnichannel.configure do |c|
  c.base_url = "https://multichannel-api.qiscus.com" # default
  c.sdk_url  = "https://api.qiscus.com"              # default
  c.logger   = Rails.logger                          # default: no-op (NullLogger)
end
```

`base_url` dipakai endpoint Omnichannel; `sdk_url` dipakai endpoint SDK
(`comment.load_by_room`, `sdk.upload_from_url`).

---

## 3. Membuat client

```ruby
client = Qiscus::Omnichannel::Client.new(
  app_code:    ENV.fetch("QISCUS_APP_CODE"),
  app_secret:  ENV.fetch("QISCUS_APP_SECRET"),
  admin_token: ENV["QISCUS_ADMIN_TOKEN"] # opsional, hanya untuk endpoint admin
)
```

### Mendapatkan `admin_token` saat runtime

```ruby
body  = client.login_admin("admin@example.com", "password")
token = body.dig("data", "user", "authentication_token")

# pakai untuk client baru yang butuh akses admin
admin_client = Qiscus::Omnichannel::Client.new(
  app_code: ..., app_secret: ..., admin_token: token
)
```

Client meng-expose resource lewat method (lazy, di-memoize):

```
client.room  client.comment  client.agent     client.bot
client.contact  client.channel  client.config  client.broadcast
client.whatsapp  client.sdk  client.helper
```

---

## 4. Bentuk return value & error handling

Sebagian besar method mengembalikan **hash JSON utuh** dari API. Sebagian helper
sudah meng-unwrap ke value yang berguna (Array / String / Hash) — ditandai di
tiap contoh dan di [tabel method](#12-daftar-method-yang-sering-dipakai).

Status HTTP `>= 400` di-raise sebagai exception. Semua turunan dari
`Qiscus::Omnichannel::Error`:

```ruby
begin
  client.room.tag(room_id, "vip")
rescue Qiscus::Omnichannel::Error::NotFound => e        # 404
  # ...
rescue Qiscus::Omnichannel::Error::Unauthenticated => e # 401
  # ...
rescue Qiscus::Omnichannel::Error => e                  # fallback semua error
  e.status # => Integer (mis. 422)
  e.body   # => String (raw response body)
end
```

| Status | Exception                            |
|--------|--------------------------------------|
| 400    | `Error::BadRequest`                  |
| 401    | `Error::Unauthenticated`             |
| 402    | `Error::PaymentRequired`             |
| 404    | `Error::NotFound`                    |
| 429    | `Error::TooManyRequests`             |
| 4xx lain | `Error::ClientError`               |
| 5xx    | `Error::ServerError`                 |

---

## 5. Room

```ruby
# Ambil data customer dari sebuah room (sudah di-unwrap ke hash customer_room)
customer = client.room.customer(room_id)
# => { "name" => "...", "id" => ..., "channel" => ..., ... }

# Additional info / user properties room
info = client.room.get_additional_info(room_id)
props = info.dig("data", "extras", "user_properties")

# Set (replace) user properties
client.room.set_additional_info(
  [{ "key" => "order_id", "value" => "INV-001" }],
  room_id
)

# Tambah properties tanpa menghapus yang lama (merge + uniq)
client.room.add_additional_info(
  [{ "key" => "vip", "value" => "true" }],
  room_id
)

# Tagging
client.room.tag(room_id, "complaint")

# Assign / allocate agent (lihat use case di bagian 11)
client.room.assign_agent(agent_id, room_id)   # assign agent spesifik
client.room.allocate_agent(room_id)           # biar Qiscus auto-pilih agent

# Aktif/nonaktifkan bot di room
client.room.activate_bot(room_id, true)   # nyalakan
client.room.activate_bot(room_id, false)  # matikan (mis. saat handover ke agent)

# Tandai room selesai
client.room.resolved(room_id, "handled by tier-2") # notes opsional
```

---

## 6. Comment

```ruby
# Ambil SEMUA comment di room (otomatis paginate semua halaman).
# Return: Array of comment hash.
comments = client.comment.load_by_room(room_id)

comments.each do |c|
  puts "#{c['username']}: #{c['message']}"
end
```

> Endpoint ini lewat `sdk_url`. Pagination ditangani otomatis (per 20),
> berhenti saat halaman terakhir.

---

## 7. Agent

```ruby
# Semua agent (auto-paginate). Return: Array.
agents = client.agent.all

# Satu halaman saja. Return: hash JSON utuh.
page = client.agent.list(page: 1, limit: 20)

# Agent yang TERSEDIA untuk di-assign ke room tertentu (butuh admin_token).
# Return: Array.
available = client.agent.available(room_id)
```

---

## 8. Bot

```ruby
# Kirim pesan text dari bot ke room
client.bot.send_message("Halo, ada yang bisa dibantu?", room_id)

# Handover ke divisi / role tertentu
client.bot.assign_division("billing", room_id)

# Kirim interactive message (WhatsApp) lewat bot
client.bot.send_interactive(channel_id, payload_hash)
```

---

## 9. WhatsApp & Broadcast

```ruby
# Kirim text WhatsApp langsung (di luar bot)
client.whatsapp.send_text("628123456789", "Pesananmu sudah dikirim 📦", channel_id)

# Kirim interactive flow
client.whatsapp.send_flow("628123456789", channel_id, flow_payload)

# Daftar template HSM yang sudah approved (auto-paginate). Return: Array.
templates = client.broadcast.list_templates

# Broadcast ke 1 nomor
client.broadcast.send_client_broadcast(
  "628123456789", channel_id, "template_name", "namespace", "id", { "1" => "Budi" }
)

# Broadcast ke banyak nomor
client.broadcast.send_multiple_target(
  ["628111", "628222"], channel_id, "template_name", "namespace", "id"
)
```

---

## 10. Contact, Channel, Config, SDK

```ruby
# Contact: set custom property
client.contact.set_properties(contact_id, "loyalty_tier", "gold")

# Channel
client.channel.all                 # hash JSON utuh
client.channel.wa_channels         # Array channel WhatsApp
client.channel.wa_channel(123)     # satu channel WA by id, atau nil

# Config (butuh admin_token)
client.config.get_webhook_new_session
client.config.set_webhook_new_session("https://app.example.com/webhook", true)
client.config.get_office_hours

# SDK: upload file dari URL, return URL hasil upload (String) atau nil
url = client.sdk.upload_from_url("https://src.example.com/foto.png")
```

---

## 11. Use case: custom agent allocation

Skenario umum: ada **webhook new-session** dari Qiscus saat customer baru masuk.
Kamu ingin logika alokasi sendiri — misal pilih agent yang available, kalau ada
assign manual; kalau tidak ada serahkan ke auto-allocation Qiscus; lalu matikan
bot dan tandai room dengan tag.

```ruby
class AgentRouter
  def initialize(client)
    @client = client
  end

  # room_id didapat dari payload webhook new-session
  def route(room_id)
    available = @client.agent.available(room_id) # butuh admin_token

    if available.empty?
      # Tidak ada agent bebas → serahkan ke allocator bawaan Qiscus
      @client.room.allocate_agent(room_id)
      @client.room.tag(room_id, "auto-allocated")
    else
      # Custom pick: contoh sederhana ambil agent pertama.
      # Ganti dengan logika sendiri (round-robin, beban kerja, skill, dll).
      agent = available.first
      @client.room.assign_agent(agent["id"], room_id)
      @client.room.tag(room_id, "manual-allocated")
    end

    # Handover dari bot ke human: matikan bot di room ini
    @client.room.activate_bot(room_id, false)
  rescue Qiscus::Omnichannel::Error => e
    Qiscus::Omnichannel.config.logger.error("[allocation] room=#{room_id} #{e.status}: #{e.body}")
    raise
  end
end

router = AgentRouter.new(client)
router.route(room_id)
```

Variasi pemilihan agent (ganti baris `available.first`):

```ruby
# Round-robin sederhana berdasarkan jumlah room aktif terkecil
agent = available.min_by { |a| a["current_customer_count"].to_i }

# Filter berdasarkan custom field / skill di payload agent
agent = available.find { |a| a["type"] == "senior" } || available.first
```

Method inti yang dipakai di alur ini:

- `client.agent.available(room_id)` → daftar agent yang bisa di-assign
- `client.room.assign_agent(agent_id, room_id)` → assign manual
- `client.room.allocate_agent(room_id)` → auto-allocate bawaan Qiscus
- `client.room.activate_bot(room_id, false)` → matikan bot saat handover
- `client.room.tag(room_id, name)` → tandai untuk reporting/filtering
- `client.room.resolved(room_id, notes)` → tutup room saat selesai

---

## 12. Daftar method yang sering dipakai

`✓` di kolom *unwrap* = sudah dikembalikan sebagai Array/String/Hash siap pakai;
sisanya mengembalikan hash JSON utuh dari API.

| Method                                              | mode    | unwrap | Keterangan                          |
|-----------------------------------------------------|---------|:------:|-------------------------------------|
| `room.customer(room_id)`                            | default | ✓ Hash | Data customer room                  |
| `room.get_additional_info(room_id)`                 | default |        | User properties room                |
| `room.set_additional_info(props, room_id)`          | default |        | Replace properties                  |
| `room.add_additional_info(props, room_id)`          | default |        | Merge + uniq                        |
| `room.assign_agent(agent_id, room_id)`              | default |        | Assign agent spesifik               |
| `room.allocate_agent(room_id)`                      | default |        | Auto-allocate Qiscus                |
| `room.tag(room_id, name)`                           | default |        | Tag room                            |
| `room.activate_bot(room_id, bool)`                  | bot     |        | On/off bot di room                  |
| `room.resolved(room_id, notes=nil)`                 | default |        | Tutup room                          |
| `comment.load_by_room(room_id)`                     | sdk     | ✓ Array| Semua comment (auto-paginate)       |
| `agent.all`                                         | default | ✓ Array| Semua agent (auto-paginate)         |
| `agent.list(page:, limit:)`                         | default |        | Satu halaman                        |
| `agent.available(room_id)`                          | admin   | ✓ Array| Agent available untuk room          |
| `bot.send_message(msg, room_id)`                    | bot     |        | Kirim text dari bot                 |
| `bot.assign_division(role, room_id)`                | bot     |        | Handover ke divisi                  |
| `whatsapp.send_text(phone, msg, channel_id)`        | default |        | Kirim text WA                       |
| `broadcast.list_templates`                          | default | ✓ Array| Template HSM approved               |
| `channel.wa_channels`                               | default | ✓ Array| Channel WhatsApp                    |
| `contact.set_properties(id, key, value)`            | default |        | Custom property contact             |
| `sdk.upload_from_url(url)`                          | upload  | ✓ Str  | URL hasil upload (atau nil)         |
| `config.set_webhook_new_session(url, bool)`         | admin   |        | Set webhook new session             |

> Method bermode `admin` butuh `admin_token` saat init client. Mode `bot` / `sdk`
> / `upload` otomatis pakai `app_secret`/`app_code` — tidak ada setup tambahan.
