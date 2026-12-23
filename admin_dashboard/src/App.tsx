import { useCallback, useEffect, useMemo, useState, type FormEvent } from 'react';
import { Activity, ArrowDownRight, ArrowUpRight, BookOpen, Boxes, Check, ChevronDown, CircleHelp, LayoutDashboard, LogOut, Menu, Package, Plus, Search, Settings, ShoppingBag, SlidersHorizontal, Trash2, Users, X } from 'lucide-react';
import { apiBase, getToken, request, saveToken } from './api';
import { ORDER_STATUSES, type Book, type Category, type Order, type User } from './types';

type Section = 'Overview' | 'Books' | 'Categories' | 'Orders' | 'Customers';
type DashboardData = { stats: { totalBooks: number; totalUsers: number; totalOrders: number; grossSales: number; orderStatusCounts: Record<string, number> }; recentOrders: Order[] };
const money = (value: number) => `Rs. ${Number(value || 0).toLocaleString('en-PK')}`;
const dateText = (value?: string) => value ? new Date(value).toLocaleDateString() : '—';

export default function App() {
  const [token, setToken] = useState(getToken());
  const [me, setMe] = useState<User | null>(null);
  const [section, setSection] = useState<Section>('Overview');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');
  const [mobileNav, setMobileNav] = useState(false);
  const signOut = useCallback(() => { saveToken(null); setToken(null); setMe(null); }, []);
  useEffect(() => {
    if (!token) return;
    request<{ user: User }>('/auth/me').then(({ user }) => {
      if (user.role !== 'admin') throw new Error('This account does not have administrator access.');
      setMe(user);
    }).catch((reason: Error) => { setError(reason.message); signOut(); });
  }, [token, signOut]);

  const login = async (email: string, password: string) => {
    setBusy(true); setError('');
    try { const response = await request<{ token: string; user: User }>('/auth/login', { method: 'POST', body: JSON.stringify({ email, password }) }); if (response.user.role !== 'admin') throw new Error('This account does not have administrator access.'); saveToken(response.token); setToken(response.token); setMe(response.user); }
    catch (reason) { setError((reason as Error).message); }
    finally { setBusy(false); }
  };
  const flash = (message: string) => { setNotice(message); window.setTimeout(() => setNotice(''), 3500); };
  if (!token || !me) return <Login error={error} busy={busy} onLogin={login} />;
  const nav: { title: Section; icon: typeof LayoutDashboard }[] = [
    { title: 'Overview', icon: LayoutDashboard }, { title: 'Books', icon: BookOpen }, { title: 'Categories', icon: Boxes }, { title: 'Orders', icon: Package }, { title: 'Customers', icon: Users },
  ];
  return <div className="shell">
    <aside className={`sidebar ${mobileNav ? 'sidebar-open' : ''}`}>
      <div className="brand"><span className="brand-mark"><BookOpen size={21}/></span><span>Chest<span className="accent-text">OfBooks</span><small>ADMIN CONSOLE</small></span></div>
      <div className="nav-label">WORKSPACE</div>
      <nav>{nav.map(({ title, icon: Icon }) => <button key={title} onClick={() => { setSection(title); setMobileNav(false); }} className={`nav-item ${section === title ? 'active' : ''}`}><Icon size={18}/>{title}</button>)}</nav>
      <div className="sidebar-bottom"><div className="help-card"><CircleHelp size={18}/><b>Need a hand?</b><span>Check the admin guide for tips.</span></div><button className="nav-item" onClick={() => flash(`API: ${apiBase}`)}><Settings size={18}/>Settings</button><button className="nav-item" onClick={signOut}><LogOut size={18}/>Sign out</button></div>
    </aside>
    {mobileNav && <button className="nav-scrim" aria-label="Close navigation" onClick={() => setMobileNav(false)}/>}
    <main className="main-area">
      <header className="topbar"><button className="icon-button mobile-menu" onClick={() => setMobileNav(!mobileNav)} aria-label="Toggle navigation"><Menu/></button><div className="crumb">Workspace <span>/</span> <b>{section}</b></div><div className="top-actions"><span className="workspace-tag">STORE MANAGEMENT</span><div className="avatar">{me.name.slice(0,1).toUpperCase()}</div><div className="profile-label"><b>{me.name}</b><small>Administrator</small></div><ChevronDown size={15}/></div></header>
      <section className="content">
        {error && <div className="alert error"><span>{error}</span><button onClick={() => setError('')}><X size={16}/></button></div>}
        {notice && <div className="alert success"><Check size={17}/>{notice}</div>}
        {section === 'Overview' && <Overview onSection={setSection}/>}
        {section === 'Books' && <Books onFlash={flash}/>}
        {section === 'Categories' && <Categories onFlash={flash}/>}
        {section === 'Orders' && <Orders onFlash={flash}/>}
        {section === 'Customers' && <Customers/>}
      </section>
      <footer className="footer">ChestOfBooks Admin <span>•</span> Local management workspace</footer>
    </main>
  </div>;
}

function Login({ error, busy, onLogin }: { error: string; busy: boolean; onLogin: (email: string, password: string) => void }) {
  const submit = (event: FormEvent<HTMLFormElement>) => { event.preventDefault(); const data = new FormData(event.currentTarget); onLogin(String(data.get('email')), String(data.get('password'))); };
  return <div className="login-screen"><div className="login-card"><div className="brand login-brand"><span className="brand-mark"><BookOpen size={23}/></span><span>Chest<span className="accent-text">OfBooks</span><small>ADMIN CONSOLE</small></span></div><div className="eyebrow">STAFF ACCESS</div><h1>Welcome back.</h1><p>Sign in to manage your ChestOfBooks catalog.</p>{error && <div className="alert error">{error}</div>}<form onSubmit={submit} className="form-stack"><label>Email address<input name="email" type="email" placeholder="admin@bookstore.local" autoComplete="username" required/></label><label>Password<input name="password" type="password" placeholder="Enter your password" autoComplete="current-password" required/></label><button className="button primary full" disabled={busy}>{busy ? 'Signing in…' : 'Sign in to dashboard'}</button></form>{import.meta.env.DEV && <div className="demo-hint"><b>Local demo account</b><span>admin@bookstore.local</span><span>AdminPass123!</span></div>}<small className="login-foot">Protected with server-side administrator permissions</small></div></div>;
}

function Overview({ onSection }: { onSection: (section: Section) => void }) {
  const [data, setData] = useState<DashboardData | null>(null);
  const [orders, setOrders] = useState<Order[]>([]);
  const [books, setBooks] = useState<Book[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  useEffect(() => {
    Promise.all([
      request<DashboardData>('/admin/dashboard'),
      request<{ orders: Order[] }>('/admin/orders'),
      loadAdminBooks(),
    ]).then(([dashboard, orderData, bookData]) => {
      setData(dashboard);
      setOrders(orderData.orders);
      setBooks(bookData);
    }).catch((reason: Error) => setError(reason.message)).finally(() => setLoading(false));
  }, []);

  const activeOrders = orders.filter((order) => order.status !== 'Cancelled');
  const revenue = activeOrders.reduce((sum, order) => sum + Number(order.total || 0), 0);
  const months = Array.from({ length: 6 }, (_, index) => {
    const date = new Date();
    date.setDate(1);
    date.setMonth(date.getMonth() - (5 - index));
    const total = activeOrders.filter((order) => {
      const created = new Date(order.createdAt);
      return created.getFullYear() === date.getFullYear() && created.getMonth() === date.getMonth();
    }).reduce((sum, order) => sum + Number(order.total || 0), 0);
    return { label: date.toLocaleDateString(undefined, { month: 'short' }), total };
  });
  const maxMonth = Math.max(...months.map((month) => month.total), 0);
  const bestsellers = Object.entries(activeOrders.reduce<Record<string, number>>((totals, order) => {
    for (const item of order.items || []) totals[item.title] = (totals[item.title] || 0) + item.quantity;
    return totals;
  }, {})).sort((a, b) => b[1] - a[1]).slice(0, 5);
  const lowStock = [...books].filter((book) => book.stock <= 5).sort((a, b) => a.stock - b.stock).slice(0, 6);
  const outOfStock = books.filter((book) => book.stock === 0).length;

  const cards = data ? [
    { label: 'Total books', value: data.stats.totalBooks, icon: BookOpen },
    { label: 'Total orders', value: data.stats.totalOrders, icon: ShoppingBag },
    { label: 'Total users', value: data.stats.totalUsers, icon: Users },
    { label: 'Total revenue', value: money(revenue), icon: Activity },
  ] : [];
  return <>
    <PageHeading eyebrow="YOUR STORE AT A GLANCE" title="Good day, Admin" sub="A clear view of your catalog, orders, and readers." action={<span className="date-chip">{new Date().toLocaleDateString(undefined,{weekday:'short',month:'short',day:'numeric',year:'numeric'})}</span>}/>
    {error && <div className="alert error">{error}</div>}
    {loading ? <Loader/> : <>
      <div className="stat-grid">{cards.map(({ label, value, icon: Icon }) => <article className="stat-card" key={label}><div className="stat-top"><span>{label}</span><span className="stat-icon"><Icon size={17}/></span></div><strong>{value}</strong><small>{label === 'Total revenue' ? 'Non-cancelled COD orders' : 'Live store records'}</small></article>)}</div>
      <div className="analytics-layout">
        <section className="panel sales-panel">
          <div className="panel-heading"><div><h2>Sales analytics</h2><p>Non-cancelled order value over the last six months</p></div></div>
          <div className="sales-chart" role="img" aria-label="Monthly non-cancelled order value for the last six months">
            {months.map((month) => <div className="bar-group" key={month.label}>
              <span className="bar-value">{month.total ? money(month.total) : '—'}</span>
              <div className="bar-track"><div className="bar-fill" style={{ height: maxMonth ? `${(month.total / maxMonth) * 100}%` : '0%' }}/></div>
              <span className="bar-label">{month.label}</span>
            </div>)}
          </div>
        </section>
        <section className="panel status-panel">
          <div className="panel-heading"><div><h2>Order status</h2><p>Current fulfillment overview</p></div><SlidersHorizontal size={17} className="muted-icon"/></div>
          {Object.entries(data?.stats.orderStatusCounts || {}).filter(([,count]) => count > 0).map(([status,count]) => <div className="status-line" key={status}><span><StatusBadge status={status}/></span><b>{count}</b></div>)}
          {!data?.stats.totalOrders && <div className="empty-block">Order statuses will appear here.</div>}
          <button className="button secondary full" onClick={() => onSection('Orders')}>Manage orders</button>
        </section>
      </div>
      <div className="dashboard-grid overview-lists">
        <section className="panel">
          <div className="panel-heading"><div><h2>Recent orders</h2><p>Latest customer checkouts</p></div><button className="text-button" onClick={() => onSection('Orders')}>View all <ArrowUpRight size={14}/></button></div>
          <div className="table-wrap"><table><thead><tr><th>ORDER</th><th>CUSTOMER</th><th>DATE</th><th>AMOUNT</th><th>STATUS</th></tr></thead><tbody>{(data?.recentOrders || []).slice(0,6).map((order) => <tr key={order._id}><td className="mono">{order.orderNumber}</td><td><b>{order.customerName}</b><small className="cell-sub">{order.customerEmail}</small></td><td>{dateText(order.createdAt)}</td><td>{money(order.total)}</td><td><StatusBadge status={order.status}/></td></tr>)}{!data?.recentOrders.length && <EmptyRow colSpan={5} text="No orders yet. They'll appear here after checkout."/>}</tbody></table></div>
        </section>
        <section className="panel insight-panel">
          <div className="panel-heading"><div><h2>Bestselling books</h2><p>Units in non-cancelled orders</p></div></div>
          {bestsellers.length ? bestsellers.map(([title, count], index) => <div className="insight-row" key={title}><span className="rank">0{index + 1}</span><b>{title}</b><small>{count} sold</small></div>) : <div className="empty-block">Best sellers will appear after completed checkouts.</div>}
        </section>
      </div>
      <section className="panel inventory-panel">
        <div className="panel-heading"><div><h2>Inventory overview</h2><p>{outOfStock} titles currently out of stock</p></div><button className="text-button" onClick={() => onSection('Books')}>Manage books <ArrowUpRight size={14}/></button></div>
        {lowStock.length ? <div className="inventory-list">{lowStock.map((book) => <div className="inventory-row" key={book._id}><span className="inventory-title"><b>{book.title}</b><small>{book.author}</small></span><span className={book.stock === 0 ? 'stock-out' : 'stock-low'}>{book.stock === 0 ? 'Out of stock' : `${book.stock} left`}</span></div>)}</div> : <div className="empty-block">No low-stock titles in the catalog.</div>}
      </section>
    </>}
  </>;
}

async function loadAdminBooks() {
  let page = 1;
  let total = 0;
  const books: Book[] = [];
  do {
    const result = await request<{ books: Book[]; total: number }>(`/admin/books?page=${page}&limit=100`);
    books.push(...result.books);
    total = result.total;
    page += 1;
  } while (books.length < total);
  return books;
}

function Books({ onFlash }: { onFlash: (text: string) => void }) {
  const [books, setBooks] = useState<Book[]>([]);
  const [loading, setLoading] = useState(true);
  const [query, setQuery] = useState('');
  const [category, setCategory] = useState('');
  const [availability, setAvailability] = useState('all');
  const [page, setPage] = useState(1);
  const [editing, setEditing] = useState<Book | null | false>(false);
  const [modalOpen, setModalOpen] = useState(false);
  const [error, setError] = useState('');
  const pageSize = 12;
  const reload = useCallback(() => {
    setLoading(true);
    setError('');
    loadAdminBooks().then(setBooks).catch((reason: Error) => setError(reason.message)).finally(() => setLoading(false));
  }, []);
  useEffect(reload, [reload]);
  useEffect(() => setModalOpen(editing !== false), [editing]);
  useEffect(() => setPage(1), [query, category, availability]);
  const categories = [...new Set(books.map((book) => book.category).filter(Boolean))].sort();
  const filtered = books.filter((book) => {
    const matchesQuery = `${book.title} ${book.author} ${book.category}`.toLowerCase().includes(query.toLowerCase());
    const matchesCategory = !category || book.category === category;
    const matchesAvailability = availability === 'all' || (availability === 'available' && book.stock > 0) || (availability === 'low' && book.stock > 0 && book.stock <= 5) || (availability === 'out' && book.stock === 0);
    return matchesQuery && matchesCategory && matchesAvailability;
  });
  const pageCount = Math.max(1, Math.ceil(filtered.length / pageSize));
  const shown = filtered.slice((page - 1) * pageSize, page * pageSize);
  const del = async (book: Book) => {
    if (!window.confirm(`Delete “${book.title}” from the catalog?`)) return;
    try { await request(`/admin/books/${book._id}`, { method: 'DELETE' }); onFlash('Book removed from the catalog.'); reload(); }
    catch (reason) { setError((reason as Error).message); }
  };
  const save = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    const form = new FormData(event.currentTarget);
    const payload = Object.fromEntries(form.entries());
    payload.price = Number(payload.price) as unknown as FormDataEntryValue;
    payload.stock = Number(payload.stock) as unknown as FormDataEntryValue;
    payload.featured = (form.get('featured') === 'on') as unknown as FormDataEntryValue;
    try {
      await request(editing ? `/admin/books/${editing._id}` : '/admin/books', { method: editing ? 'PATCH' : 'POST', body: JSON.stringify(payload) });
      setModalOpen(false);
      onFlash(editing ? 'Book changes saved.' : 'Book added to the catalog.');
      reload();
    } catch (reason) { setError((reason as Error).message); }
  };
  return <>
    <PageHeading eyebrow="CATALOG MANAGEMENT" title="Books" sub="Keep your catalog accurate and up to date." action={<button className="button primary" onClick={() => setEditing(null)}><Plus size={17}/>Add book</button>}/>
    {error && <div className="alert error">{error}<button onClick={() => setError('')}><X size={16}/></button></div>}
    <section className="panel">
      <div className="toolbar book-toolbar">
        <div className="search-box"><Search size={17}/><input value={query} onChange={(event) => setQuery(event.target.value)} placeholder="Search title, author, category…"/></div>
        <select className="select-control" value={category} onChange={(event) => setCategory(event.target.value)} aria-label="Filter by category"><option value="">All categories</option>{categories.map((name) => <option key={name}>{name}</option>)}</select>
        <select className="select-control" value={availability} onChange={(event) => setAvailability(event.target.value)} aria-label="Filter by availability"><option value="all">All stock</option><option value="available">In stock</option><option value="low">Low stock</option><option value="out">Out of stock</option></select>
        <span className="results-count">{filtered.length} titles</span>
      </div>
      <div className="table-wrap"><table><thead><tr><th>BOOK</th><th>CATEGORY</th><th>PRICE</th><th>STOCK</th><th>STATUS</th><th>RATING</th><th>ACTIONS</th></tr></thead><tbody>
        {loading ? <LoadingRow colSpan={7}/> : shown.map((book) => <tr key={book._id}>
          <td><div className="book-cell"><Cover book={book}/><span><b>{book.title}</b><small className="cell-sub">{book.author}</small></span></div></td>
          <td><span className="category-chip">{book.category}</span></td><td>{money(book.price)}</td>
          <td><span className={book.stock === 0 ? 'stock-out' : book.stock <= 5 ? 'stock-low' : ''}>{book.stock} units</span></td>
          <td><span className={`availability ${book.stock === 0 ? 'availability-out' : 'availability-in'}`}>{book.stock === 0 ? 'Unavailable' : 'Available'}</span></td>
          <td>★ {Number(book.rating).toFixed(1)}</td>
          <td><div className="row-actions"><button className="small-button" onClick={() => setEditing(book)}>Edit</button><button className="icon-button danger-icon" onClick={() => del(book)} aria-label={`Delete ${book.title}`}><Trash2 size={16}/></button></div></td>
        </tr>)}
        {!loading && !shown.length && <EmptyRow colSpan={7} text="No books match these filters."/>}
      </tbody></table></div>
      {!loading && filtered.length > 0 && <div className="pagination"><span>Showing {(page - 1) * pageSize + 1}–{Math.min(page * pageSize, filtered.length)} of {filtered.length}</span><div><button className="small-button" onClick={() => setPage((current) => Math.max(1, current - 1))} disabled={page === 1}>Previous</button><span className="page-count">Page {page} of {pageCount}</span><button className="small-button" onClick={() => setPage((current) => Math.min(pageCount, current + 1))} disabled={page === pageCount}>Next</button></div></div>}
    </section>
    {modalOpen && editing !== false && <BookForm book={editing || undefined} onClose={() => setEditing(false)} onSubmit={save}/>}
  </>;
}

function BookForm({book,onClose,onSubmit}:{book?:Book;onClose:()=>void;onSubmit:(event:FormEvent<HTMLFormElement>)=>void}){return <Modal title={book?'Edit book':'Add a book'} onClose={onClose}><form className="form-grid" onSubmit={onSubmit}><label>Title<input name="title" required defaultValue={book?.title}/></label><label>Author<input name="author" required defaultValue={book?.author}/></label><label>Publisher<input name="publisher" maxLength={120} defaultValue={book?.publisher}/></label><label>ISBN<input name="isbn" maxLength={40} defaultValue={book?.isbn}/></label><label>Category<input name="category" required list="category-options" defaultValue={book?.category}/><datalist id="category-options">{['Fiction','Mystery','Fantasy','Science','History','Self-Help','Technology','Romance'].map((x)=><option key={x}/>)}</datalist></label><label>Price (PKR)<input type="number" name="price" min="0" step="1" required defaultValue={book?.price}/></label><label>Stock<input type="number" name="stock" min="0" step="1" required defaultValue={book?.stock}/></label><label>Release date<input type="date" name="releaseDate" defaultValue={book?.releaseDate?.slice(0,10)}/></label><label className="span-2">Cover image URL<input name="coverUrl" type="url" defaultValue={book?.coverUrl}/></label><label className="span-2">Description<textarea name="description" rows={3} defaultValue={book?.description}/></label><label className="check-label span-2"><input name="featured" type="checkbox" defaultChecked={book?.featured}/> Feature this title on the home page</label><div className="modal-actions span-2"><button type="button" className="button secondary" onClick={onClose}>Cancel</button><button className="button primary">{book?'Save changes':'Add book'}</button></div></form></Modal>}

function Categories({onFlash}:{onFlash:(text:string)=>void}){const[categories,setCategories]=useState<Category[]>([]),[name,setName]=useState(''),[description,setDescription]=useState(''),[error,setError]=useState('');const reload=useCallback(()=>request<{categories:Category[]}>('/admin/categories').then(x=>setCategories(x.categories)).catch(e=>setError(e.message)),[]);useEffect(()=>{void reload();},[reload]);const add=async(e:FormEvent)=>{e.preventDefault();try{await request('/admin/categories',{method:'POST',body:JSON.stringify({name,description})});setName('');setDescription('');onFlash('Category created.');reload();}catch(x){setError((x as Error).message);}};const del=async(c:Category)=>{if(!window.confirm(`Delete category “${c.name}”?`))return;try{await request(`/admin/categories/${c._id}`,{method:'DELETE'});onFlash('Category deleted.');reload();}catch(e){setError((e as Error).message);}};return <><PageHeading eyebrow="ORGANIZE YOUR CATALOG" title="Categories" sub="Group titles so readers can find their next favorite."/>{error&&<div className="alert error">{error}</div>}<div className="dashboard-grid category-layout"><section className="panel"><div className="panel-heading"><div><h2>All categories</h2><p>{categories.length} collections</p></div></div><div className="category-list">{categories.map(c=><div className="category-row" key={c._id}><span className="category-icon"><BookOpen size={17}/></span><span className="grow"><b>{c.name}</b><small className="cell-sub">{c.description||'Book collection'}</small></span><button className="icon-button danger-icon" aria-label={`Delete ${c.name}`} onClick={()=>del(c)}><Trash2 size={16}/></button></div>)}</div></section><section className="panel"><div className="panel-heading"><div><h2>New category</h2><p>Add a collection to the store</p></div></div><form className="form-stack" onSubmit={add}><label>Category name<input required minLength={2} value={name} onChange={e=>setName(e.target.value)} placeholder="e.g. Travel"/></label><label>Description<textarea rows={4} value={description} onChange={e=>setDescription(e.target.value)} placeholder="A short description for readers"/></label><button className="button primary">Create category</button></form></section></div></>}

function Orders({onFlash}:{onFlash:(text:string)=>void}){const[orders,setOrders]=useState<Order[]>([]),[query,setQuery]=useState(''),[status,setStatus]=useState(''),[loading,setLoading]=useState(true),[error,setError]=useState('');const reload=useCallback(()=>{setLoading(true);const params=new URLSearchParams();if(query)params.set('q',query);if(status)params.set('status',status);request<{orders:Order[]}>(`/admin/orders?${params}`).then(x=>setOrders(x.orders)).catch(e=>setError(e.message)).finally(()=>setLoading(false));},[query,status]);useEffect(()=>{const timer=window.setTimeout(reload,180);return()=>clearTimeout(timer);},[reload]);const update=async(order:Order,next:string)=>{try{await request(`/admin/orders/${order._id}/status`,{method:'PATCH',body:JSON.stringify({status:next})});onFlash(`Order ${order.orderNumber} updated.`);reload();}catch(e){setError((e as Error).message);}};return <><PageHeading eyebrow="FULFILLMENT" title="Orders" sub="Review orders and update customers as they move through delivery."/><div className="panel"><div className="toolbar"><div className="search-box"><Search size={17}/><input value={query} onChange={e=>setQuery(e.target.value)} placeholder="Search order or customer…"/></div><select className="select-control" value={status} onChange={e=>setStatus(e.target.value)}><option value="">All statuses</option>{ORDER_STATUSES.map(s=><option key={s}>{s}</option>)}</select><span className="results-count">{orders.length} orders</span></div>{error&&<div className="alert error">{error}</div>}<div className="table-wrap"><table><thead><tr><th>ORDER</th><th>CUSTOMER</th><th>ITEMS</th><th>DELIVERY</th><th>TOTAL</th><th>STATUS</th></tr></thead><tbody>{loading?<LoadingRow colSpan={6}/>:orders.map(o=><tr key={o._id}><td><b className="mono">{o.orderNumber}</b><small className="cell-sub">{dateText(o.createdAt)}</small></td><td><b>{o.customerName}</b><small className="cell-sub">{o.customerEmail}</small></td><td>{(o.items||[]).reduce((n,i)=>n+i.quantity,0)} item(s)<small className="cell-sub">{o.items?.[0]?.title}{o.items?.length>1?` +${o.items.length-1} more`:''}</small></td><td>{o.address?.city||'—'}<small className="cell-sub">{o.address?.line1||''}</small></td><td>{money(o.total)}</td><td><select className={`status-select status-${o.status.toLowerCase().replace(/ /g,'-')}`} value={o.status} onChange={e=>update(o,e.target.value)} aria-label={`Status for ${o.orderNumber}`}>{ORDER_STATUSES.map(s=><option key={s}>{s}</option>)}</select></td></tr>)}{!loading&&!orders.length&&<EmptyRow colSpan={6} text="No orders match these filters."/>}</tbody></table></div></div></>}

function Customers(){const[users,setUsers]=useState<User[]>([]),[query,setQuery]=useState(''),[loading,setLoading]=useState(true),[error,setError]=useState('');useEffect(()=>{const timer=setTimeout(()=>{setLoading(true);request<{users:User[]}>(`/admin/users?q=${encodeURIComponent(query)}`).then(x=>setUsers(x.users)).catch(e=>setError(e.message)).finally(()=>setLoading(false));},150);return()=>clearTimeout(timer);},[query]);return <><PageHeading eyebrow="CUSTOMER DIRECTORY" title="Customers" sub="View registered reader accounts and their contact details."/><section className="panel"><div className="toolbar"><div className="search-box"><Search size={17}/><input value={query} onChange={e=>setQuery(e.target.value)} placeholder="Search name or email…"/></div><span className="results-count">{users.length} customers</span></div>{error&&<div className="alert error">{error}</div>}<div className="table-wrap"><table><thead><tr><th>READER</th><th>EMAIL</th><th>ACCOUNT</th></tr></thead><tbody>{loading?<LoadingRow colSpan={3}/>:users.filter(u=>u.role==='customer').map(u=><tr key={u._id}><td><div className="customer-cell"><span className="avatar">{u.name.slice(0,1).toUpperCase()}</span><b>{u.name}</b></div></td><td>{u.email}</td><td><span className="category-chip">Reader</span></td></tr>)}{!loading&&!users.filter(u=>u.role==='customer').length&&<EmptyRow colSpan={3} text="No customer accounts found."/>}</tbody></table></div></section></>}

function PageHeading({eyebrow,title,sub,action}:{eyebrow:string;title:string;sub:string;action?:React.ReactNode}){return <div className="page-heading"><div><div className="eyebrow">{eyebrow}</div><h1>{title}</h1><p>{sub}</p></div>{action}</div>}
function StatusBadge({status}:{status:string}){return <span className={`status-badge status-${status.toLowerCase().replace(/ /g,'-')}`}><i/>{status}</span>}
function Cover({book}:{book:Book}){return <div className="cover">{book.coverUrl&&<img src={book.coverUrl} alt="" onError={e=>{e.currentTarget.style.display='none'}}/>}<BookOpen size={16}/></div>}
function Loader(){return <div className="loader-wrap"><div className="loader"/>Loading store overview…</div>}
function EmptyRow({colSpan,text}:{colSpan:number;text:string}){return <tr><td colSpan={colSpan}><div className="empty-block">{text}</div></td></tr>}
function LoadingRow({colSpan}:{colSpan:number}){return <tr><td colSpan={colSpan}><div className="empty-block">Loading records…</div></td></tr>}
function Modal({title,onClose,children}:{title:string;onClose:()=>void;children:React.ReactNode}){return <div className="modal-backdrop" role="presentation" onMouseDown={e=>{if(e.target===e.currentTarget)onClose();}}><section className="modal" role="dialog" aria-modal="true" aria-label={title}><div className="modal-title"><div><span className="eyebrow">CATALOG</span><h2>{title}</h2></div><button className="icon-button" onClick={onClose} aria-label="Close"><X size={18}/></button></div>{children}</section></div>}
