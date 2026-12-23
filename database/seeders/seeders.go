// Package seeders lists database seeders. Seeders must be idempotent.
package seeders

import (
	"context"
	"database/sql"
)

// Exec has the exact signature of go.laravel.com/db.Exec.
type Exec func(ctx context.Context, query string, args ...any) (sql.Result, error)

type Seeder struct {
	Name string
	Run  func(ctx context.Context, exec Exec) error
}

// All lists all seeders in run order.
var All []Seeder

func register(name string, run func(ctx context.Context, exec Exec) error) {
	All = append(All, Seeder{Name: name, Run: run})
}
