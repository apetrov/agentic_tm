class DocsController < ApplicationController
  def agents
    send_file Rails.root.join("AGENTS.md"),
      type: "text/markdown; charset=utf-8",
      disposition: "inline"
  end
end
