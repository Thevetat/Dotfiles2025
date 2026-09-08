# Interactive `herdr` uses the SSH-safe launcher. hd also works immediately in
# existing shells and from launchers; the underlying executable stays upstream.
herdr() {
  "$HOME/.local/bin/hd" "$@"
}
