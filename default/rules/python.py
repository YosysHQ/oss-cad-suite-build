from src.base import SourceLocation, Target

SourceLocation(
	name = 'python3',
	vcs = 'git',
	location = 'https://github.com/python/cpython',
	revision = 'tags/v3.11.6',
	license_file = 'LICENSE',
)

Target(
	name = 'python3',
	sources = [ 'python3' ],
	dependencies = [ 'python3-native' ],
	patches = [ 'python3.11.6-mingw.diff', 'python3.11.6-darwin.diff' ],
)

Target(
	name = 'python3-native',
	sources = [ 'python3' ],
	build_native = True,
)
