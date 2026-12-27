"""One-shot screenshot handoff from the Windows hotkey to a WSL Herdr pane."""
import os
from pathlib import Path
import socket
import subprocess
import sys

# Use the local user's private runtime directory, not the server's WSL_INTEROP.
endpoint = Path(f'/run/user/{os.getuid()}/herdr-snip.sock')
PNG = b'\x89PNG\r\n\x1a\n'

# This process is launched by the desktop via wsl.exe, not by the Herdr server.
# Keep the original PNG when available and never put a snip on Session 0's clipboard.
READ_IMAGE = r'''
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
$data = [Windows.Forms.Clipboard]::GetDataObject()
$png = $data.GetData('PNG')
if ($png -isnot [IO.MemoryStream]) {
    $image = [Windows.Forms.Clipboard]::GetImage()
    if (!$image) { exit 1 }
    $png = New-Object IO.MemoryStream
    $image.Save($png, [Drawing.Imaging.ImageFormat]::Png)
}
$png.WriteTo([Console]::OpenStandardOutput())
'''


def offer():
    image = subprocess.check_output(
        ['/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe',
         '-NoProfile', '-NonInteractive', '-Sta', '-Command', READ_IMAGE],
        timeout=5,
    )
    if not image.startswith(PNG):
        raise SystemExit(1)
    os.umask(0o077)
    with socket.socket(socket.AF_UNIX) as server:
        endpoint.unlink(missing_ok=True)
        server.bind(str(endpoint))
        inode = endpoint.stat().st_ino
        server.listen(1)
        # Return to AutoHotkey only once the reader can connect. No PNG on disk.
        if os.fork():
            return
        os.setsid()
        with open(os.devnull, 'r+b') as devnull:
            for fd in (0, 1, 2):
                os.dup2(devnull.fileno(), fd)
        try:
            server.settimeout(5)
            reader, _ = server.accept()
            with reader:
                reader.settimeout(5)
                reader.sendall(image)
        finally:
            # A second Ctrl+V may have replaced this offer already.
            if endpoint.exists() and endpoint.stat().st_ino == inode:
                endpoint.unlink()


def receive():
    with socket.socket(socket.AF_UNIX) as client:
        client.settimeout(5)
        client.connect(str(endpoint))
        while chunk := client.recv(65536):
            sys.stdout.buffer.write(chunk)


if __name__ == '__main__':
    if sys.argv[1:] == ['offer']:
        offer()
    elif sys.argv[1:] == ['receive']:
        receive()
    else:
        raise SystemExit(2)
