# SPDX-License-Identifier: Apache-2.0
"""`nashi permission` and `nashi notification tap`.

The files and the socket are stated in docs/spec/UserNotifications/LocalNotifications.md,
"Session files and socket". The root `nashi` script passes its own helpers in as `nashi`.
"""
import json
import os
import socket
import stat

# As for every request a session has taken (docs/spec/NashiHost/SessionRequests.md).
ANSWER_LIMIT = 600


def add_commands(commands):
    permission = commands.add_parser("permission", help="answer a permission request of the session's app")
    permission.add_argument("service")
    permission.add_argument("answer", choices=("grant", "deny", "reset"))
    notification = commands.add_parser("notification", help="act on a notification of the session's app")
    notification.add_argument("operation", choices=("tap",))
    notification.add_argument("identifier")
    return permission, notification


def write_atomically(path, text):
    staged = path.with_name(f"{path.name}.{os.getpid()}")
    with staged.open("x", encoding="utf-8") as file:
        file.write(text)
    staged.replace(path)


def command(directory, name, identifier=""):
    """Sends one command to the app's notification socket. False where the app serves none."""
    fd = os.open(directory, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW)
    try:
        address = f"/proc/self/fd/{fd}/notifications.sock"
        try:
            if not stat.S_ISSOCK(os.lstat(address).st_mode):
                raise ValueError(f"{directory / 'notifications.sock'} must be a socket")
        except FileNotFoundError:
            return False
        with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as client:
            client.settimeout(ANSWER_LIMIT)
            try:
                try:
                    client.connect(address)
                except ConnectionRefusedError:
                    return False
                client.sendall(name.encode("ascii") + identifier.encode("utf-8"))
                client.shutdown(socket.SHUT_WR)
                with client.makefile("rb") as file:
                    response = file.read()
            except TimeoutError as error:
                raise TimeoutError("the app did not answer the notification request "
                                   f"within {ANSWER_LIMIT} seconds") from error
        if response == b"\0":
            return True
        if not response.startswith(b"\1"):
            raise ValueError("the app ended without answering the notification command")
        raise ValueError(response[1:].decode("utf-8"))
    finally:
        os.close(fd)


def permission(nashi, root, args):
    if args.service != "notifications":
        raise nashi.UnimplementedInput(f"unimplemented API reached: nashi permission {args.service}")
    if args.answer == "reset":
        raise nashi.UnimplementedInput("unimplemented API reached: nashi permission notifications reset")
    directory = nashi.session_directory(root, args.session)
    _, container = nashi.installed_app(nashi.private_directory(root), nashi.app_for_session(root, args.session))
    library = container / "Library"
    library.mkdir(mode=0o700, exist_ok=True)
    # The app makes this directory too, so only its kind is asked for.
    if not stat.S_ISDIR(library.lstat().st_mode):
        raise ValueError(f"{library} must be a directory")
    write_atomically(library / "org.nashi.notification-answer", args.answer + "\n")
    command(directory, "s")


def tap(nashi, root, args):
    directory = nashi.session_directory(root, args.session)
    missing = f"no notification to tap with identifier {args.identifier}"
    # Asked before the app is brought forward, so a wrong identifier changes nothing.
    if not command(directory, "f", args.identifier):
        raise ValueError(missing)
    if nashi.session_request(directory, 10, "life cycle"):
        raise ValueError("invalid life cycle response")
    if not command(directory, "t", args.identifier):
        raise ValueError(missing)


def run(nashi, root, args):
    {"permission": permission, "notification": tap}[args.command](nashi, root, args)
    nashi.rest(nashi.session_directory(root, args.session), args.command)
    if args.json or os.environ.get("NASHI_OUTPUT") == "json":
        print(json.dumps({"ok": True}))
