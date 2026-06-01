# DesignViewer

A small internal Rails app to **manage Claude design projects**.

- Sign in with Google — only **@toptal.com** accounts are allowed.
- Create **projects**; each project has **versions**.
- A version is a `.zip` exported from Claude design. On upload it's stored and
  **extracted**, then previewed live in the browser (and downloadable).
- Delete versions and projects at will. Everything is shared across all
  logged-in toptal.com users.

## Stack

- Ruby (see `.ruby-version`), Rails 8.1, PostgreSQL
- Tailwind CSS, Hotwire (Turbo/Stimulus), import maps
- Active Storage (zip uploads), `rubyzip` (extraction)
- `omniauth-google-oauth2` (auth)

## Setup

1. **Install dependencies**

   ```bash
   bundle install
   ```

   PostgreSQL must be installed and running. On macOS:

   ```bash
   brew install postgresql@16
   brew services start postgresql@16
   ```

2. **Google OAuth credentials**

   Create an OAuth 2.0 Client (type: *Web application*) in the
   [Google Cloud Console](https://console.cloud.google.com/apis/credentials):

   - Authorized redirect URI: `http://localhost:3000/auth/google_oauth2/callback`
   - Configure the OAuth consent screen (internal is fine for a toptal.com org).

   Store the credentials in Rails' encrypted credentials:

   ```bash
   bin/rails credentials:edit
   ```

   Add (keeping any existing keys):

   ```yaml
   google:
     client_id: your-client-id
     client_secret: your-client-secret
   ```

   The initializer reads `Rails.application.credentials.google` first, falling
   back to `GOOGLE_CLIENT_ID` / `GOOGLE_CLIENT_SECRET` env vars (handy for
   production/Kamal deploys, where you'd also share `config/master.key` via
   `RAILS_MASTER_KEY`).

   The login flow always re-verifies the email ends with `@toptal.com`
   server-side, regardless of the Google `hd` hint.

3. **Database**

   ```bash
   bin/rails db:create db:migrate
   ```

4. **Run**

   ```bash
   bin/dev
   ```

   Visit http://localhost:3000.

## How it works

- `User.from_omniauth` upserts users; `SessionsController#create` enforces the
  `@toptal.com` domain.
- `ArchiveExtractor` (`app/services/archive_extractor.rb`) unzips an uploaded
  archive into `storage/extracted/<version_id>/`, guarding against zip-slip,
  and detects the entry HTML (`index.html` preferred).
- `PreviewsController#serve` streams files from that directory; the project page
  embeds each version in a sandboxed `<iframe>` pointed at its entry file so
  relative asset paths resolve.
- Deleting a version removes its extracted files (`after_destroy_commit`) and
  its attached blob; deleting a project cascades to its versions.

## Notes

- Extraction runs synchronously on upload (designs are small). For large
  archives, move `ArchiveExtractor` into an Active Job (Solid Queue is already
  configured).
