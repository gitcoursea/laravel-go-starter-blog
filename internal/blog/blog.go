// Package blog holds the blog domain: plain structs and the Store contract.
// It has no HTTP and no SQL, so it is trivial to test and to swap the backing store.
package blog

import (
	"context"
	"errors"
	"time"
)

// Post statuses mirror the `status` enum in entity/blog.entity.json.
const (
	StatusDraft     = "draft"
	StatusPublished = "published"
)

// ErrNotFound is returned by a Store when a post does not exist.
var ErrNotFound = errors.New("blog: not found")

type Category struct {
	ID          string
	Slug        string
	Name        string
	Description string
}

type Author struct {
	ID   string
	Slug string
	Name string
	Bio  string
}

type Post struct {
	ID          string
	Slug        string
	Title       string
	Excerpt     string
	Body        string
	Status      string
	PublishedAt time.Time
	Category    *Category // nil when the post is uncategorised
	Author      Author
}

// Filter narrows ListPosts. Public pages MUST set PublishedOnly.
type Filter struct {
	CategorySlug  string
	PublishedOnly bool
}

// Store is the read contract the public site depends on.
// A SQL-backed Store and MemoryStore both satisfy it.
type Store interface {
	ListPosts(ctx context.Context, f Filter) ([]Post, error)
	// FindPost returns ErrNotFound when the slug is missing, or (when
	// publishedOnly is true) when the post is not published.
	FindPost(ctx context.Context, slug string, publishedOnly bool) (*Post, error)
	ListCategories(ctx context.Context) ([]Category, error)
}
