export interface Book {
  id: string;
  title: string;
  author: string;
  coverUrl?: string;
  readingProgress: number;
  totalPages: number;
  keywords: string[];
  personalRating: number;
  excerpts: Excerpt[];
  thoughts: Thought[];
  createdAt: number;
  updatedAt: number;
}

export interface Excerpt {
  id: string;
  content: string;
  pageNumber?: number;
  themes: string[];
  createdAt: number;
}

export interface Thought {
  id: string;
  content: string;
  createdAt: number;
}

export interface Theme {
  name: string;
  bookIds: string[];
  excerptIds: string[];
}

export class BookModel {
  private static instance: BookModel;
  private books: Book[] = [];
  private themes: Map<string, Theme> = new Map();

  static getInstance(): BookModel {
    if (!BookModel.instance) {
      BookModel.instance = new BookModel();
    }
    return BookModel.instance;
  }

  generateId(): string {
    return Date.now().toString() + Math.random().toString(36).substring(2, 9);
  }

  getAllBooks(): Book[] {
    return this.books;
  }

  getBookById(id: string): Book | undefined {
    return this.books.find(book => book.id === id);
  }

  addBook(title: string, author: string, totalPages: number, coverUrl?: string): Book {
    const book: Book = {
      id: this.generateId(),
      title,
      author,
      coverUrl,
      readingProgress: 0,
      totalPages,
      keywords: [],
      personalRating: 0,
      excerpts: [],
      thoughts: [],
      createdAt: Date.now(),
      updatedAt: Date.now()
    };
    this.books.push(book);
    return book;
  }

  updateBook(id: string, updates: Partial<Book>): Book | undefined {
    const index = this.books.findIndex(book => book.id === id);
    if (index !== -1) {
      this.books[index] = {
        ...this.books[index],
        ...updates,
        updatedAt: Date.now()
      };
      return this.books[index];
    }
    return undefined;
  }

  deleteBook(id: string): boolean {
    const index = this.books.findIndex(book => book.id === id);
    if (index !== -1) {
      this.books.splice(index, 1);
      this.removeBookFromThemes(id);
      return true;
    }
    return false;
  }

  updateReadingProgress(id: string, progress: number): Book | undefined {
    return this.updateBook(id, { readingProgress: Math.min(progress, 100) });
  }

  addExcerpt(bookId: string, content: string, pageNumber?: number, themes: string[] = []): Excerpt | undefined {
    const book = this.getBookById(bookId);
    if (book) {
      const excerpt: Excerpt = {
        id: this.generateId(),
        content,
        pageNumber,
        themes,
        createdAt: Date.now()
      };
      book.excerpts.push(excerpt);
      book.updatedAt = Date.now();
      themes.forEach(theme => this.addToTheme(theme, bookId, excerpt.id));
      return excerpt;
    }
    return undefined;
  }

  addThought(bookId: string, content: string): Thought | undefined {
    const book = this.getBookById(bookId);
    if (book) {
      const thought: Thought = {
        id: this.generateId(),
        content,
        createdAt: Date.now()
      };
      book.thoughts.push(thought);
      book.updatedAt = Date.now();
      return thought;
    }
    return undefined;
  }

  deleteExcerpt(bookId: string, excerptId: string): boolean {
    const book = this.getBookById(bookId);
    if (book) {
      const index = book.excerpts.findIndex(e => e.id === excerptId);
      if (index !== -1) {
        const excerpt = book.excerpts[index];
        excerpt.themes.forEach(theme => this.removeFromTheme(theme, bookId, excerptId));
        book.excerpts.splice(index, 1);
        book.updatedAt = Date.now();
        return true;
      }
    }
    return false;
  }

  searchBooks(keyword: string): Book[] {
    const lowerKeyword = keyword.toLowerCase();
    return this.books.filter(book =>
      book.title.toLowerCase().includes(lowerKeyword) ||
      book.author.toLowerCase().includes(lowerKeyword) ||
      book.keywords.some(k => k.toLowerCase().includes(lowerKeyword)) ||
      book.excerpts.some(e => e.content.toLowerCase().includes(lowerKeyword)) ||
      book.thoughts.some(t => t.content.toLowerCase().includes(lowerKeyword))
    );
  }

  filterByKeyword(keyword: string): Book[] {
    const lowerKeyword = keyword.toLowerCase();
    return this.books.filter(book =>
      book.keywords.some(k => k.toLowerCase().includes(lowerKeyword))
    );
  }

  private addToTheme(themeName: string, bookId: string, excerptId: string): void {
    const normalizedTheme = themeName.trim();
    if (!normalizedTheme) return;

    if (!this.themes.has(normalizedTheme)) {
      this.themes.set(normalizedTheme, { name: normalizedTheme, bookIds: [], excerptIds: [] });
    }
    const theme = this.themes.get(normalizedTheme)!;
    if (!theme.bookIds.includes(bookId)) {
      theme.bookIds.push(bookId);
    }
    if (!theme.excerptIds.includes(excerptId)) {
      theme.excerptIds.push(excerptId);
    }
  }

  private removeFromTheme(themeName: string, bookId: string, excerptId: string): void {
    const theme = this.themes.get(themeName);
    if (theme) {
      theme.bookIds = theme.bookIds.filter(id => id !== bookId);
      theme.excerptIds = theme.excerptIds.filter(id => id !== excerptId);
      if (theme.bookIds.length === 0) {
        this.themes.delete(themeName);
      }
    }
  }

  private removeBookFromThemes(bookId: string): void {
    this.themes.forEach((theme, name) => {
      theme.bookIds = theme.bookIds.filter(id => id !== bookId);
      theme.excerptIds = theme.excerptIds.filter(id => !id.startsWith(bookId));
      if (theme.bookIds.length === 0) {
        this.themes.delete(name);
      }
    });
  }

  getAllThemes(): Theme[] {
    return Array.from(this.themes.values());
  }

  getThemeExcerpts(themeName: string): { book: Book; excerpt: Excerpt }[] {
    const theme = this.themes.get(themeName);
    if (!theme) return [];

    const result: { book: Book; excerpt: Excerpt }[] = [];
    theme.excerptIds.forEach(excerptId => {
      const book = this.books.find(b => b.excerpts.some(e => e.id === excerptId));
      if (book) {
        const excerpt = book.excerpts.find(e => e.id === excerptId);
        if (excerpt) {
          result.push({ book, excerpt });
        }
      }
    });
    return result;
  }

  getBooksByTheme(themeName: string): Book[] {
    const theme = this.themes.get(themeName);
    if (!theme) return [];
    return this.books.filter(book => theme.bookIds.includes(book.id));
  }
}