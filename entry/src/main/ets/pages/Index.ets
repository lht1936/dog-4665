import { BookModel, Book, Excerpt, Thought, Theme } from '../model/BookModel';

@Entry
@Component
struct Index {
  @State message: string = '我的读书笔记';
  @State books: Book[] = [];
  @State searchText: string = '';
  @State selectedTag: string = '';
  @State currentView: string = 'list';
  @State selectedBook: Book | null = null;
  @State selectedTheme: Theme | null = null;
  @State themeExcerpts: { book: Book; excerpt: Excerpt }[] = [];
  @State allTags: string[] = [];
  @State isAddBookDialogOpen: boolean = false;
  @State isAddExcerptDialogOpen: boolean = false;
  @State isAddThoughtDialogOpen: boolean = false;
  @State newBookTitle: string = '';
  @State newBookAuthor: string = '';
  @State newBookPages: string = '';
  @State newExcerptContent: string = '';
  @State newExcerptPage: string = '';
  @State newExcerptThemes: string = '';
  @State newThoughtContent: string = '';
  @State newKeyword: string = '';
  @State allThemes: Theme[] = [];

  private bookModel: BookModel = BookModel.getInstance();

  aboutToAppear() {
    this.loadBooks();
  }

  loadBooks() {
    this.books = this.bookModel.getAllBooks();
    this.updateTagsAndThemes();
  }

  updateTagsAndThemes() {
    const tagSet = new Set<string>();
    this.books.forEach(book => {
      book.keywords.forEach(k => tagSet.add(k));
    });
    this.allTags = Array.from(tagSet);
    this.allThemes = this.bookModel.getAllThemes();
  }

  addBook() {
    if (this.newBookTitle && this.newBookAuthor && this.newBookPages) {
      this.bookModel.addBook(this.newBookTitle, this.newBookAuthor, parseInt(this.newBookPages));
      this.loadBooks();
      this.newBookTitle = '';
      this.newBookAuthor = '';
      this.newBookPages = '';
      this.isAddBookDialogOpen = false;
    }
  }

  deleteBook(bookId: string) {
    this.bookModel.deleteBook(bookId);
    this.loadBooks();
    if (this.selectedBook && this.selectedBook.id === bookId) {
      this.selectedBook = null;
      this.currentView = 'list';
    }
  }

  addExcerpt() {
    if (this.selectedBook && this.newExcerptContent) {
      const themes = this.newExcerptThemes.split(',').map(t => t.trim()).filter(t => t);
      this.bookModel.addExcerpt(this.selectedBook.id, this.newExcerptContent,
        this.newExcerptPage ? parseInt(this.newExcerptPage) : undefined, themes);
      this.loadBooks();
      this.selectedBook = this.bookModel.getBookById(this.selectedBook.id) || null;
      this.newExcerptContent = '';
      this.newExcerptPage = '';
      this.newExcerptThemes = '';
      this.isAddExcerptDialogOpen = false;
    }
  }

  addThought() {
    if (this.selectedBook && this.newThoughtContent) {
      this.bookModel.addThought(this.selectedBook.id, this.newThoughtContent);
      this.loadBooks();
      this.selectedBook = this.bookModel.getBookById(this.selectedBook.id) || null;
      this.newThoughtContent = '';
      this.isAddThoughtDialogOpen = false;
    }
  }

  deleteExcerpt(excerptId: string) {
    if (this.selectedBook) {
      this.bookModel.deleteExcerpt(this.selectedBook.id, excerptId);
      this.loadBooks();
      this.selectedBook = this.bookModel.getBookById(this.selectedBook.id) || null;
    }
  }

  updateProgress(progress: number) {
    if (this.selectedBook) {
      this.bookModel.updateReadingProgress(this.selectedBook.id, progress);
      this.loadBooks();
      this.selectedBook = this.bookModel.getBookById(this.selectedBook.id) || null;
    }
  }

  updateRating(rating: number) {
    if (this.selectedBook) {
      this.bookModel.updateBook(this.selectedBook.id, { personalRating: rating });
      this.loadBooks();
      this.selectedBook = this.bookModel.getBookById(this.selectedBook.id) || null;
    }
  }

  addKeyword() {
    if (this.selectedBook && this.newKeyword) {
      const keywords = this.selectedBook.keywords || [];
      if (!keywords.includes(this.newKeyword)) {
        this.bookModel.updateBook(this.selectedBook.id, { keywords: [...keywords, this.newKeyword] });
        this.loadBooks();
        this.selectedBook = this.bookModel.getBookById(this.selectedBook.id) || null;
      }
      this.newKeyword = '';
    }
  }

  removeKeyword(keyword: string) {
    if (this.selectedBook) {
      const keywords = this.selectedBook.keywords.filter(k => k !== keyword);
      this.bookModel.updateBook(this.selectedBook.id, { keywords });
      this.loadBooks();
      this.selectedBook = this.bookModel.getBookById(this.selectedBook.id) || null;
    }
  }

  getFilteredBooks(): Book[] {
    let filtered = this.books;

    if (this.searchText) {
      filtered = this.bookModel.searchBooks(this.searchText);
    }

    if (this.selectedTag) {
      filtered = filtered.filter(book =>
        book.keywords.some(k => k.toLowerCase().includes(this.selectedTag.toLowerCase()))
      );
    }

    return filtered;
  }

  viewThemeDetails(theme: Theme) {
    this.selectedTheme = theme;
    this.themeExcerpts = this.bookModel.getThemeExcerpts(theme.name);
    this.currentView = 'themeDetail';
  }

  build() {
    Stack() {
      if (this.currentView === 'list') {
        this.bookListView()
      } else if (this.currentView === 'detail') {
        this.bookDetailView()
      } else if (this.currentView === 'themeDetail') {
        this.themeDetailView()
      } else if (this.currentView === 'themes') {
        this.themesView()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  bookListView() {
    Column() {
      Row() {
        Text(this.message)
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .padding(16)

        Blank()

        Button('主题')
          .fontSize(14)
          .onClick(() => {
            this.currentView = 'themes';
          })
          .margin({ right: 8 })
      }
      .width('100%')
      .backgroundColor('#FFFFFF')

      TextInput({ placeholder: '搜索书籍、作者、关键词...' })
        .width('90%')
        .height(40)
        .margin({ top: 12, bottom: 8 })
        .onChange((value: string) => {
          this.searchText = value;
        })

      if (this.allTags.length > 0) {
        Scroll() {
          Row() {
            ForEach(this.allTags, (tag: string) => {
              Text(tag)
                .fontSize(12)
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .backgroundColor(this.selectedTag === tag ? '#4CAF50' : '#E0E0E0')
                .fontColor(this.selectedTag === tag ? '#FFFFFF' : '#333333')
                .borderRadius(16)
                .margin({ right: 8 })
                .onClick(() => {
                  this.selectedTag = this.selectedTag === tag ? '' : tag;
                })
            })
          }
        }
        .width('90%')
        .scrollable(ScrollDirection.Horizontal)
        .margin({ bottom: 8 })
      }

      List() {
        ForEach(this.getFilteredBooks(), (book: Book) => {
          ListItem() {
            this.bookCard(book)
          }
          .onClick(() => {
            this.selectedBook = book;
            this.currentView = 'detail';
          })
        })
      }
      .width('100%')
      .layoutWeight(1)
      .alignListItem(ListItemAlign.Start)

      Button('添加书籍')
        .width('80%')
        .height(48)
        .fontSize(16)
        .margin(16)
        .onClick(() => {
          this.isAddBookDialogOpen = true;
        })
    }
    .width('100%')
    .height('100%')

    if (this.isAddBookDialogOpen) {
      this.addBookDialog()
    }
  }

  @Builder
  bookCard(book: Book) {
    Column() {
      Row() {
        Column() {
          Text(book.title)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          Text(book.author)
            .fontSize(14)
            .fontColor('#666666')
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        Column() {
          Text(book.personalRating > 0 ? '★'.repeat(book.personalRating) : '未评分')
            .fontSize(14)
            .fontColor('#FF9800')

          Text(`${book.readingProgress}%`)
            .fontSize(12)
            .fontColor('#4CAF50')
            .margin({ top: 4 })
        }
      }

      Progress({ value: book.readingProgress, total: 100 })
        .width('100%')
        .height(4)
        .margin({ top: 8 })
        .color('#4CAF50')

      if (book.keywords.length > 0) {
        Row() {
          ForEach(book.keywords.slice(0, 3), (keyword: string) => {
            Text(keyword)
              .fontSize(10)
              .padding({ left: 8, right: 8, top: 2, bottom: 2 })
              .backgroundColor('#E8F5E9')
              .fontColor('#4CAF50')
              .borderRadius(8)
              .margin({ right: 4, top: 6 })
          })
          if (book.keywords.length > 3) {
            Text(`+${book.keywords.length - 3}`)
              .fontSize(10)
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .backgroundColor('#E0E0E0')
              .fontColor('#666666')
              .borderRadius(8)
              .margin({ top: 6 })
          }
        }
        .margin({ top: 6 })
      }

      Row() {
        Text(`摘录 ${book.excerpts.length}`)
          .fontSize(12)
          .fontColor('#999999')
          .margin({ right: 16 })

        Text(`感想 ${book.thoughts.length}`)
          .fontSize(12)
          .fontColor('#999999')
      }
      .margin({ top: 8 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .margin({ left: 16, right: 16, top: 8 })
    .borderRadius(12)
    .shadow({ radius: 4, color: '#10000000' })
  }

  @Builder
  bookDetailView() {
    if (!this.selectedBook) {
      return;
    }

    Column() {
      Row() {
        Button('← 返回')
          .fontSize(14)
          .onClick(() => {
            this.currentView = 'list';
            this.selectedBook = null;
          })
          .margin(8)

        Text(this.selectedBook.title)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ right: 60 })
      }
      .backgroundColor('#FFFFFF')
      .width('100%')

      Scroll() {
        Column() {
          Row() {
            Column() {
              Text(this.selectedBook.author)
                .fontSize(14)
                .fontColor('#666666')

              Row() {
                Text('阅读进度: ')
                  .fontSize(14)
                  .fontColor('#666666')

                Text(`${this.selectedBook.readingProgress}%`)
                  .fontSize(14)
                  .fontColor('#4CAF50')
                  .fontWeight(FontWeight.Bold)
              }
              .margin({ top: 8 })
            }
            .alignItems(HorizontalAlign.Start)

            Blank()

            Column() {
              Text('个人评分')
                .fontSize(12)
                .fontColor('#666666')

              Row() {
                ForEach([1, 2, 3, 4, 5], (rating: number) => {
                  Text('★')
                    .fontSize(20)
                    .fontColor(rating <= this.selectedBook!.personalRating ? '#FF9800' : '#D0D0D0')
                    .onClick(() => {
                      this.updateRating(rating);
                    })
                })
              }
              .margin({ top: 4 })
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .margin({ top: 12 })

          Row() {
            Slider({
              value: this.selectedBook.readingProgress,
              min: 0,
              max: 100,
              step: 5,
              style: SliderStyle.OutSet
            })
              .layoutWeight(1)
              .onChange((value: number) => {
                this.updateProgress(value);
              })

            Text(`${this.selectedBook.readingProgress}%`)
              .fontSize(14)
              .width(50)
              .textAlign(TextAlign.End)
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .margin({ top: 12 })

          Column() {
            Row() {
              Text('关键词')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)

              Blank()

              Text('+ 添加')
                .fontSize(14)
                .fontColor('#4CAF50')
                .onClick(() => {
                  this.addKeyword();
                })
            }

            Row() {
              TextInput({ placeholder: '输入关键词' })
                .layoutWeight(1)
                .height(36)
                .onChange((value: string) => {
                  this.newKeyword = value;
                })
                .onSubmit(() => {
                  this.addKeyword();
                })

              Button('添加')
                .height(36)
                .margin({ left: 8 })
                .onClick(() => {
                  this.addKeyword();
                })
            }
            .margin({ top: 8 })

            if (this.selectedBook.keywords.length > 0) {
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(this.selectedBook.keywords, (keyword: string) => {
                  Row() {
                    Text(keyword)
                      .fontSize(12)
                      .padding({ left: 10, right: 4, top: 4, bottom: 4 })

                    Text('×')
                      .fontSize(12)
                      .fontColor('#999999')
                      .onClick(() => {
                        this.removeKeyword(keyword);
                      })
                  }
                  .backgroundColor('#E8F5E9')
                  .fontColor('#4CAF50')
                  .borderRadius(12)
                  .margin({ right: 8, top: 8 })
                })
              }
              .margin({ top: 8 })
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .margin({ top: 12 })

          Row() {
            Button('添加摘录')
              .fontSize(14)
              .layoutWeight(1)
              .margin({ right: 8 })
              .onClick(() => {
                this.isAddExcerptDialogOpen = true;
              })

            Button('添加感想')
              .fontSize(14)
              .layoutWeight(1)
              .onClick(() => {
                this.isAddThoughtDialogOpen = true;
              })
          }
          .margin({ top: 12 })

          if (this.selectedBook.excerpts.length > 0) {
            Column() {
              Text('摘录')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .width('100%')
                .padding({ bottom: 8 })

              ForEach(this.selectedBook.excerpts, (excerpt: Excerpt) => {
                Column() {
                  Text(`"${excerpt.content}"`)
                    .fontSize(14)
                    .fontStyle(FontStyle.Italic)
                    .fontColor('#333333')

                  if (excerpt.pageNumber) {
                    Text(`— 第${excerpt.pageNumber}页`)
                      .fontSize(12)
                      .fontColor('#999999')
                      .alignSelf(ItemAlign.End)
                      .margin({ top: 4 })
                  }

                  if (excerpt.themes.length > 0) {
                    Row() {
                      ForEach(excerpt.themes, (theme: string) => {
                        Text(theme)
                          .fontSize(10)
                          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                          .backgroundColor('#FFF3E0')
                          .fontColor('#FF9800')
                          .borderRadius(8)
                          .margin({ right: 4, top: 6 })
                      })
                    }
                    .margin({ top: 6 })
                    .alignSelf(ItemAlign.Start)
                  }

                  Text('×')
                    .fontSize(16)
                    .fontColor('#CCCCCC')
                    .alignSelf(ItemAlign.End)
                    .position({ x: '95%', y: 0 })
                    .onClick(() => {
                      this.deleteExcerpt(excerpt.id);
                    })
                }
                .width('100%')
                .padding(12)
                .backgroundColor('#FAFAFA')
                .borderRadius(8)
                .margin({ top: 8 })
              })
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .margin({ top: 12 })
          }

          if (this.selectedBook.thoughts.length > 0) {
            Column() {
              Text('感想')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .width('100%')
                .padding({ bottom: 8 })

              ForEach(this.selectedBook.thoughts, (thought: Thought) => {
                Column() {
                  Text(thought.content)
                    .fontSize(14)
                    .fontColor('#333333')

                  Text(new Date(thought.createdAt).toLocaleDateString())
                    .fontSize(12)
                    .fontColor('#999999')
                    .alignSelf(ItemAlign.End)
                    .margin({ top: 4 })
                }
                .width('100%')
                .padding(12)
                .backgroundColor('#FAFAFA')
                .borderRadius(8)
                .margin({ top: 8 })
              })
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .margin({ top: 12, bottom: 20 })
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
      }
      .layoutWeight(1)
      .scrollable(ScrollDirection.Vertical)
      .align(Alignment.Top)

      Button('删除此书')
        .width('80%')
        .height(40)
        .fontSize(14)
        .fontColor('#F44336')
        .margin(16)
        .onClick(() => {
          this.deleteBook(this.selectedBook!.id);
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')

    if (this.isAddExcerptDialogOpen) {
      this.addExcerptDialog()
    }

    if (this.isAddThoughtDialogOpen) {
      this.addThoughtDialog()
    }
  }

  @Builder
  themesView() {
    Column() {
      Row() {
        Button('← 返回')
          .fontSize(14)
          .onClick(() => {
            this.currentView = 'list';
          })
          .margin(8)

        Text('主题聚合')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
      }
      .width('100%')
      .backgroundColor('#FFFFFF')

      if (this.allThemes.length === 0) {
        Column() {
          Text('暂无主题')
            .fontSize(16)
            .fontColor('#999999')
            .margin({ top: 40 })

          Text('摘录添加主题标签后将自动聚合')
            .fontSize(14)
            .fontColor('#CCCCCC')
            .margin({ top: 8 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List() {
          ForEach(this.allThemes, (theme: Theme) => {
            ListItem() {
              Row() {
                Column() {
                  Text(theme.name)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)

                  Text(`涉及 ${theme.bookIds.length} 本书，${theme.excerptIds.length} 条摘录`)
                    .fontSize(12)
                    .fontColor('#999999')
                    .margin({ top: 4 })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

                Text('>')
                  .fontSize(16)
                  .fontColor('#CCCCCC')
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
              .margin({ left: 16, right: 16, top: 8 })
            }
            .onClick(() => {
              this.viewThemeDetails(theme);
            })
          })
        }
        .width('100%')
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  themeDetailView() {
    if (!this.selectedTheme) {
      return;
    }

    Column() {
      Row() {
        Button('← 返回')
          .fontSize(14)
          .onClick(() => {
            this.currentView = 'themes';
            this.selectedTheme = null;
          })
          .margin(8)

        Text(this.selectedTheme.name)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
      }
      .width('100%')
      .backgroundColor('#FFFFFF')

      Scroll() {
        Column() {
          ForEach(this.themeExcerpts, (item: { book: Book; excerpt: Excerpt }) => {
            Column() {
              Row() {
                Text(item.book.title)
                  .fontSize(12)
                  .fontColor('#4CAF50')
                  .fontWeight(FontWeight.Medium)

                Text(` - ${item.book.author}`)
                  .fontSize(12)
                  .fontColor('#999999')
              }
              .width('100%')

              Text(`"${item.excerpt.content}"`)
                .fontSize(14)
                .fontStyle(FontStyle.Italic)
                .fontColor('#333333')
                .margin({ top: 8 })

              if (item.excerpt.pageNumber) {
                Text(`— 第${item.excerpt.pageNumber}页`)
                  .fontSize(12)
                  .fontColor('#999999')
                  .alignSelf(ItemAlign.End)
                  .margin({ top: 4 })
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .margin({ left: 16, right: 16, top: 8 })
          })
        }
        .width('100%')
        .padding({ bottom: 20 })
      }
      .layoutWeight(1)
      .scrollable(ScrollDirection.Vertical)
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  addBookDialog() {
    Stack() {
      Column() {
        Text('添加书籍')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .margin({ bottom: 16 })

        TextInput({ placeholder: '书名' })
          .width('100%')
          .height(44)
          .margin({ bottom: 8 })
          .onChange((value: string) => {
            this.newBookTitle = value;
          })

        TextInput({ placeholder: '作者' })
          .width('100%')
          .height(44)
          .margin({ bottom: 8 })
          .onChange((value: string) => {
            this.newBookAuthor = value;
          })

        TextInput({ placeholder: '总页数' })
          .width('100%')
          .height(44)
          .margin({ bottom: 16 })
          .type(InputType.Number)
          .onChange((value: string) => {
            this.newBookPages = value;
          })

        Row() {
          Button('取消')
            .layoutWeight(1)
            .margin({ right: 8 })
            .onClick(() => {
              this.isAddBookDialogOpen = false;
              this.newBookTitle = '';
              this.newBookAuthor = '';
              this.newBookPages = '';
            })

          Button('添加')
            .layoutWeight(1)
            .onClick(() => {
              this.addBook();
            })
        }
      }
      .width('85%')
      .padding(20)
      .backgroundColor('#FFFFFF')
      .borderRadius(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#80000000')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  addExcerptDialog() {
    Stack() {
      Column() {
        Text('添加摘录')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .margin({ bottom: 16 })

        TextArea({ placeholder: '摘录内容' })
          .width('100%')
          .height(100)
          .margin({ bottom: 8 })
          .onChange((value: string) => {
            this.newExcerptContent = value;
          })

        TextInput({ placeholder: '页码（可选）' })
          .width('100%')
          .height(44)
          .margin({ bottom: 8 })
          .type(InputType.Number)
          .onChange((value: string) => {
            this.newExcerptPage = value;
          })

        TextInput({ placeholder: '主题标签，用逗号分隔（可选）' })
          .width('100%')
          .height(44)
          .margin({ bottom: 16 })
          .onChange((value: string) => {
            this.newExcerptThemes = value;
          })

        Row() {
          Button('取消')
            .layoutWeight(1)
            .margin({ right: 8 })
            .onClick(() => {
              this.isAddExcerptDialogOpen = false;
              this.newExcerptContent = '';
              this.newExcerptPage = '';
              this.newExcerptThemes = '';
            })

          Button('添加')
            .layoutWeight(1)
            .onClick(() => {
              this.addExcerpt();
            })
        }
      }
      .width('85%')
      .padding(20)
      .backgroundColor('#FFFFFF')
      .borderRadius(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#80000000')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  addThoughtDialog() {
    Stack() {
      Column() {
        Text('添加感想')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .margin({ bottom: 16 })

        TextArea({ placeholder: '感想内容' })
          .width('100%')
          .height(120)
          .margin({ bottom: 16 })
          .onChange((value: string) => {
            this.newThoughtContent = value;
          })

        Row() {
          Button('取消')
            .layoutWeight(1)
            .margin({ right: 8 })
            .onClick(() => {
              this.isAddThoughtDialogOpen = false;
              this.newThoughtContent = '';
            })

          Button('添加')
            .layoutWeight(1)
            .onClick(() => {
              this.addThought();
            })
        }
      }
      .width('85%')
      .padding(20)
      .backgroundColor('#FFFFFF')
      .borderRadius(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#80000000')
    .justifyContent(FlexAlign.Center)
  }
}