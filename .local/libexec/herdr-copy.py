"""Mirror ordinary WSL clipboard writes to the foreground Herdr terminal."""
import base64
import os
import shutil
import subprocess
import sys

# Same conservative wire-size budget as Pi (100,000 base64 characters).
LIMIT = 75_000


def text_input(tool, args):
    """Return stdin (None), literal text (bytes), or False for native-only calls."""
    if tool == 'pbcopy':
        return None if not args else False
    if tool == 'wl-copy':
        types = ('text/plain', 'text/plain;charset=utf-8')
        if len(args) >= 2 and args[0] in ('-t', '--type') and args[1].lower() in types:
            args = args[2:]
        elif args and args[0].startswith('--type=') and args[0][7:].lower() in types:
            args = args[1:]
        if any(a.startswith('-') for a in args):
            return False
        return b' '.join(map(os.fsencode, args)) if args else None
    if tool == 'xsel':
        flags = set(args)
        clipboard = {'-b', '--clipboard', '-bi', '-ib'}
        if flags & clipboard and flags <= clipboard | {'-i', '--input'}:
            if not sys.stdin.isatty() or flags - {'-b', '--clipboard'}:
                return None
        return False
    # xclip defaults to PRIMARY. Don't redirect it, reads, files or image targets.
    clipboard = False
    it = iter(args)
    for arg in it:
        if arg in ('-sel', '-selection') and next(it, '') in ('c', 'clip', 'clipboard'):
            clipboard = True
        elif arg in ('-t', '-target') and next(it, '') in ('UTF8_STRING', 'STRING', 'text/plain'):
            continue
        elif arg not in ('-i', '-in', '-silent'):
            return False
    return None if clipboard else False


def main():
    tool, *args = sys.argv[1:]
    data = text_input(tool, args)
    native = ['/usr/bin/' + tool, *args]
    if tool == 'pbcopy':
        native = ['/usr/bin/xclip', '-selection', 'clipboard', *args]
    elif tool == 'xsel' and not os.path.exists(native[0]):
        # This WSL install has xclip but no xsel. Never turn a read into a write.
        selection = 'primary'
        if any(a in ('-b', '--clipboard', '-bi', '-ib', '-bo', '-ob') for a in args):
            selection = 'clipboard'
        native = ['/usr/bin/xclip', '-selection', selection]
        if any(a in ('-o', '--output', '-bo', '-ob') for a in args) or (
            sys.stdin.isatty() and not any(a in ('-i', '--input', '-bi', '-ib') for a in args)
        ):
            native.append('-out')
        elif not set(args) <= {'-p', '--primary', '-b', '--clipboard', '-i', '--input', '-bi', '-ib'}:
            sys.exit('xsel: install xsel for these options')

    # A detached helper (notably Pi's) has no controlling terminal. Never guess
    # another pane's tty. Pi handles its own OSC 52 via PI_CLIPBOARD_OSC52.
    if data is False or os.environ.get('HERDR_CLIPBOARD_LOCAL') == '1':
        os.execv(native[0], native)
    try:
        tty = open('/dev/tty', 'wb')
        if os.tcgetpgrp(tty.fileno()) != os.getpgrp():
            os.execv(native[0], native)
    except OSError:
        os.execv(native[0], native)

    if data is None:
        data = sys.stdin.buffer.read(LIMIT + 1)
        if len(data) > LIMIT:
            # Keep large and binary transfers intact without buffering whole files.
            with subprocess.Popen(native, stdin=subprocess.PIPE) as proc:
                proc.stdin.write(data)
                shutil.copyfileobj(sys.stdin.buffer, proc.stdin)
            return proc.returncode
        result = subprocess.run(native, input=data)
    else:
        result = subprocess.run(native)

    # Native first so the WSLg owner can't race the terminal clipboard write.
    if data and len(data) <= LIMIT and b'\0' not in data:
        try:
            data.decode('utf-8')
        except UnicodeDecodeError:
            return result.returncode
        tty.write(b'\033]52;c;' + base64.b64encode(data) + b'\a')
        tty.flush()
    return result.returncode


if __name__ == '__main__':
    sys.exit(main())
