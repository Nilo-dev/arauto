# Apoio aos testes que rodam em um navegador de verdade.
require "uri"
require "capybara/rspec"
require "capybara/cuprite"
require_relative "../app"

Capybara.register_driver(:arauto) do |app|
  Capybara::Cuprite::Driver.new(app, window_size: [1280, 800], browser_options: { "no-sandbox" => nil, "blink-settings" => "primaryPointerType=4,availablePointerTypes=4,primaryHoverType=2,availableHoverTypes=2" }, process_timeout: 30)
end
Capybara.server = :puma, { Silent: true }

# Os ícones dos atalhos vêm da internet; nos testes, ficam as iniciais.
NoFavicons = lambda do |env|
  return [404, { "content-type" => "text/plain" }, ["sem ícone"]] if env["PATH_INFO"].match?(%r{\A/links/\d+/icon\z})

  Arauto::App.call(env)
end

module BrowserHelpers
  def emulate(*features)
    page.driver.browser.page.command("Emulation.setEmulatedMedia",
                                     features: features.map { |name, value| { name: name, value: value } })
  end

  def js(script) = page.evaluate_script(script)

  def wait_until
    Timeout.timeout(5) { sleep 0.05 until yield }
  end
end

RSpec.shared_context "navegador" do
  include BrowserHelpers
  let(:store) { Arauto::Store.new(":memory:") }

  before do
    Arauto::App.set :store, store
    Arauto::App.set :password, nil
    Capybara.app = NoFavicons
  end

  after { emulate }
end
