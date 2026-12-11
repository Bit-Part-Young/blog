# frozen_string_literal: true

# Local preview only (`jekyll serve`).
#
# A browser that once opened a production build of this site at the server root still runs the
# theme's PWA service worker. That worker answers every request from its cache (old pages, old
# CSS), and its update check asks for `/sw.min.js`, which `jekyll serve` never serves because the
# site is mounted under `baseurl` (/blog). So the 404 repeats and the stale worker never goes away.
#
# Serve a stand-in `/sw.min.js` at the root instead: the browser installs it as an update, and it
# deletes every cache, unregisters itself and reloads open tabs. Production builds are unaffected.

module DevServiceWorkerReset
  SCRIPT = <<~JS
    self.addEventListener('install', () => self.skipWaiting());
    self.addEventListener('activate', (event) => {
      event.waitUntil((async () => {
        for (const key of await caches.keys()) await caches.delete(key);
        await self.registration.unregister();
        for (const client of await self.clients.matchAll({ type: 'window' })) client.navigate(client.url);
      })());
    });
  JS

  def mount(dir, servlet, *options)
    super
    return unless defined?(Jekyll::Commands::Serve::Servlet) && servlet == Jekyll::Commands::Serve::Servlet
    return if dir.to_s.empty? || dir.to_s == "/" # site at the root: the theme's own sw.min.js is there

    mount_proc("/sw.min.js") do |_req, res|
      res["Content-Type"] = "text/javascript"
      res["Cache-Control"] = "no-store"
      res.body = SCRIPT
    end
  end
end

if Jekyll.env != "production"
  begin
    require "webrick"
    WEBrick::HTTPServer.prepend(DevServiceWorkerReset)
  rescue LoadError
    nil
  end
end
