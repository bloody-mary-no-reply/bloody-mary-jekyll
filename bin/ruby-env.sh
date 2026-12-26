# Sourced by bin/serve and bin/test: puts Homebrew's Ruby (pinned in .ruby-version) on PATH and
# installs gems if needed. On CI the workflow provides Ruby and gems itself.

use_project_ruby() {
  [[ -n "${CI:-}" ]] && return

  local version
  version="$(<.ruby-version)"
  export PATH="$(brew --prefix "ruby@$version" 2>/dev/null)/bin:$PATH"
  require_ruby "$version"
  install_gems
}

require_ruby() {
  local actual
  actual="$(ruby -e 'print RUBY_VERSION' 2>/dev/null || echo none)"
  [[ "$actual" == "$1".* ]] && return

  echo "Ruby $1 is needed, but found: $actual. Install it with: brew install ruby@$1" >&2
  exit 1
}

install_gems() {
  bundle config set --local path vendor/bundle
  bundle check >/dev/null || bundle install
}

cd "$(dirname "${BASH_SOURCE[0]}")/.."
use_project_ruby
