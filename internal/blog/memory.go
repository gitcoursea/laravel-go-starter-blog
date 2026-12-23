package blog

import "context"

// MemoryStore is an in-memory Store for tests and demos. Posts are returned in
// the order they were given (newest first by convention).
type MemoryStore struct {
	posts      []Post
	categories []Category
}

func NewMemoryStore(posts []Post, categories []Category) *MemoryStore {
	return &MemoryStore{posts: posts, categories: categories}
}

func (m *MemoryStore) ListPosts(_ context.Context, f Filter) ([]Post, error) {
	out := make([]Post, 0, len(m.posts))
	for _, p := range m.posts {
		if f.PublishedOnly && p.Status != StatusPublished {
			continue
		}
		if f.CategorySlug != "" && (p.Category == nil || p.Category.Slug != f.CategorySlug) {
			continue
		}
		out = append(out, p)
	}
	return out, nil
}

func (m *MemoryStore) FindPost(_ context.Context, slug string, publishedOnly bool) (*Post, error) {
	for _, p := range m.posts {
		if p.Slug != slug {
			continue
		}
		if publishedOnly && p.Status != StatusPublished {
			return nil, ErrNotFound
		}
		cp := p
		return &cp, nil
	}
	return nil, ErrNotFound
}

func (m *MemoryStore) ListCategories(_ context.Context) ([]Category, error) {
	return append([]Category(nil), m.categories...), nil
}
