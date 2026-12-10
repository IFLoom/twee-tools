# Security

## Supported versions

twee-tools is before 1.0. Fixes go into the latest release, so upgrade to it (`twee-tools upgrade`) before you report a
problem.

## Reporting a problem

Report it privately through GitHub: [Report a vulnerability](https://github.com/IFLoom/twee-tools/security/advisories/new)
(the Security tab, then "Report a vulnerability"). Don't open a public issue for it.

Say what's affected, how to reproduce it and what it lets someone do. You'll get a reply in the advisory, and the fix is
credited to you when it's published, unless you'd rather it wasn't.

## Scope

What matters most is what twee-tools does with input it didn't write: Twee, Twine HTML and media files from someone
else, the `dev` server, and the downloads it makes (the install scripts, `upgrade`, and the version a project pins),
each checked against the release's checksums.
