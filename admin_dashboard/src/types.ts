export type User = { _id: string; name: string; email: string; role: string };
export type Book = { _id: string; title: string; author: string; category: string; publisher: string; isbn: string; description: string; coverUrl: string; price: number; stock: number; releaseDate: string; rating: number; featured: boolean };
export type Category = { _id: string; name: string; description: string };
export type Order = { _id: string; orderNumber: string; customerName: string; customerEmail: string; items: { title: string; quantity: number; unitPrice: number }[]; total: number; status: string; createdAt: string; address: { city: string; line1: string } };
export const ORDER_STATUSES = ['Pending', 'Confirmed', 'Processing', 'Shipped', 'Out for Delivery', 'Delivered', 'Cancelled'];
