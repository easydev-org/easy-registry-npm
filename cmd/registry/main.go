// Command registry runs a registry that contains ONLY this plugin (npm).
package main

import (
	"flag"
	"log"
	"os"
	"time"

	_ "github.com/easydev-org/easy-registry-npm"
	"github.com/easydev-org/easy-registry/core/server"
)

func main() {
	listen := flag.String("listen", ":8080", "HTTP listen address")
	data := flag.String("data", "./data", "substrate root")
	selfBase := flag.String("self-base", "", "external base URL")
	proxy := flag.String("upstream-proxy", os.Getenv("HTTPS_PROXY"), "HTTP proxy for upstream fetches (default $HTTPS_PROXY)")
	flag.Parse()
	if err := server.Serve(server.Options{
		Listen: *listen, DataDir: *data, Protocols: []string{"npm"},
		SelfBase: *selfBase, UpstreamProxy: *proxy, GCInterval: time.Hour, GCGrace: time.Hour,
	}); err != nil {
		log.Fatal(err)
	}
}
