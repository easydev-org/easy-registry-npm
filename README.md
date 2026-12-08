# easy-registry-npm

The **npm** protocol plugin for [easy-registry](https://github.com/easydev-org/easy-registry),
as an INDEPENDENT repository.

It depends only on `github.com/easydev-org/easy-registry/core` (a versioned module),
not on the registry repo or on any other protocol. Build and test it alone:

```sh
go build ./...
go test ./...
```

## Compose it into a server

Import it (blank) in the assembly that mounts protocols:

```go
import _ "github.com/easydev-org/easy-registry-npm"
```

The `init()` registers the "npm" protocol with core; the server picks it up.

## Why a separate repo

This is the plugin model: one protocol = one module = one repo, owned and released
independently. It pins a `core@vX.Y.Z`; a breaking change to core's exported API is
a major-version bump. See the registry's `docs/plugin-repos.md`.
