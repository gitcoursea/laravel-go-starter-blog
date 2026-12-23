// Package resources embeds the Go html/template views.
package resources

import "embed"

// ViewsFS holds resources/views/** (layouts/ and pages/).
//
//go:embed all:views
var ViewsFS embed.FS
