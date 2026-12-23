import bcrypt from 'bcryptjs';
import { randomUUID } from 'node:crypto';

const makeBook = (title, author, category, price, stock, releaseDate, rating, isbn) => ({
  _id: randomUUID(), title, author, category, publisher: 'ChestOfBooks Collection', isbn,
  description: `${title} is a carefully selected ${category.toLowerCase()} title from ${author}. Discover a memorable story and add a new favorite to your reading shelf.`,
  coverUrl: `https://covers.openlibrary.org/b/isbn/${isbn}-L.jpg`, price, stock, releaseDate, rating, reviewCount: Math.floor(rating * 9), popularity: Math.round(rating * 18 + stock / 3), featured: rating >= 4.7, createdAt: new Date().toISOString(),
});

export async function createSeedData({ includeDemoUsers = true } = {}) {
  const categories = ['Fiction', 'Mystery', 'Fantasy', 'Science', 'History', 'Self-Help', 'Technology', 'Romance'];
  const books = [
    makeBook('The Midnight Library', 'Matt Haig', 'Fiction', 1850, 18, '2020-08-13', 4.8, '9780525559474'),
    makeBook('The Thursday Murder Club', 'Richard Osman', 'Mystery', 2200, 12, '2020-09-03', 4.7, '9781984880963'),
    makeBook('A Court of Thorns and Roses', 'Sarah J. Maas', 'Fantasy', 2450, 9, '2015-05-05', 4.6, '9781619634442'),
    makeBook('Atomic Habits', 'James Clear', 'Self-Help', 1950, 25, '2018-10-16', 4.9, '9780735211292'),
    makeBook('Educated', 'Tara Westover', 'History', 2100, 14, '2018-02-20', 4.7, '9780399590504'),
    makeBook('Project Hail Mary', 'Andy Weir', 'Science', 2650, 10, '2021-05-04', 4.9, '9780593135204'),
    makeBook('The Silent Patient', 'Alex Michaelides', 'Mystery', 1750, 0, '2019-02-05', 4.5, '9781250301697'),
    makeBook('The Psychology of Money', 'Morgan Housel', 'Self-Help', 1600, 20, '2020-09-08', 4.8, '9780857197689'),
    makeBook('The Song of Achilles', 'Madeline Miller', 'Fiction', 2050, 8, '2011-09-20', 4.8, '9780062060624'),
    makeBook('Clean Code', 'Robert C. Martin', 'Technology', 3200, 7, '2008-08-01', 4.6, '9780132350884'),
    makeBook('The House in the Cerulean Sea', 'TJ Klune', 'Fantasy', 2300, 11, '2020-03-17', 4.7, '9781250217288'),
    makeBook('Pride and Prejudice', 'Jane Austen', 'Romance', 1250, 30, '1813-01-28', 4.8, '9780141439518'),
    makeBook('Sapiens', 'Yuval Noah Harari', 'History', 2550, 16, '2011-01-01', 4.7, '9780062316097'),
    makeBook('The Alchemist', 'Paulo Coelho', 'Fiction', 1450, 21, '1988-01-01', 4.6, '9780061122415'),
    makeBook('Deep Work', 'Cal Newport', 'Self-Help', 1800, 13, '2016-01-05', 4.5, '9781455586691'),
    makeBook('The Hobbit', 'J.R.R. Tolkien', 'Fantasy', 1700, 17, '1937-09-21', 4.9, '9780547928227'),
  ];
  const users = [];
  if (includeDemoUsers) {
    const passwordHash = await bcrypt.hash('DemoPass123!', 10);
    const adminHash = await bcrypt.hash('AdminPass123!', 10);
    users.push(
      { _id: randomUUID(), name: 'Demo Reader', email: 'demo@bookstore.local', passwordHash, role: 'customer', addresses: [], createdAt: new Date().toISOString() },
      { _id: randomUUID(), name: 'Demo Admin', email: 'admin@bookstore.local', passwordHash: adminHash, role: 'admin', addresses: [], createdAt: new Date().toISOString() },
    );
  }
  return {
    users, books,
    categories: categories.map((name) => ({ _id: randomUUID(), name, slug: name.toLowerCase().replaceAll(' ', '-'), description: `Explore our ${name.toLowerCase()} collection.` })),
    carts: [], wishlists: [], orders: [], reviews: [],
  };
}
