from collections.abc import Iterable
from importlib.metadata import entry_points
from typing import Any


def iter_command_plugins(default_args, /) -> Iterable[tuple[str, Any]]:
    ordering = default_args.get('command_ordering', '').split(',')
    ordering.append('daemon')

    unordered_commands = {
        entry_point.name: entry_point.load()
        for entry_point in entry_points(group='mailflagger.plugins.commands')}
    for prioritized_name in ordering:
        if command := unordered_commands.pop(prioritized_name, None):
            yield prioritized_name, command
    for name, command in unordered_commands.items():
        yield name, command


def iter_daemon_plugins():
    for entry_point in entry_points(group='mailflagger.plugins.daemon'):
        yield entry_point.load()
