// Package migrations lists schema migrations in deterministic (name) order.
package migrations

import (
	"cmp"
	"context"
	"database/sql"
	"slices"
)

// Exec has the exact signature of go.laravel.com/db.Exec, so a Laravel Go app
// passes db.Exec straight in while tests can pass a fake.
type Exec func(ctx context.Context, query string, args ...any) (sql.Result, error)

type Migration struct {
	Name string
	Run  func(ctx context.Context, exec Exec) error
}

// All lists all migrations sorted by name.
var All []Migration

func register(name string, run func(ctx context.Context, exec Exec) error) {
	All = append(All, Migration{Name: name, Run: run})
	slices.SortFunc(All, func(a, b Migration) int { return cmp.Compare(a.Name, b.Name) })
}
