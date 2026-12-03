# Sourced by bin/serve and bin/test: puts Homebrew's Ruby 3.3 on PATH and installs gems if needed.
# On CI the workflow provides Ruby and gems itself.

use_project_ruby() {
  [[ -n "${CI:-}" ]] && return

  local ruby_bin
  ruby_bin="$(brew --prefix ruby@3.3 2>/dev/null)/bin"
  if [[ ! -x "$ruby_bin/ruby" ]]; then
    echo "Ruby 3.3 not found. Install it with: brew install ruby@3.3" >&2
    exit 1
  fi

  export PATH="$ruby_bin:$PATH"
  bundle config set --local path vendor/bundle
  bundle check >/dev/null || bundle install
}

cd "$(dirname "${BASH_SOURCE[0]}")/.."
use_project_ruby
