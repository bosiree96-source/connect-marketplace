"use client";

import { useMemo, useState } from "react";

const categories = ["All", "Electronics", "Fashion", "Home & Living", "Beauty", "Food"];

const products = [
  { id: 1, name: "Everyday wireless headphones", category: "Electronics", price: 3499, seller: "Urban Tech", rating: "4.8", tag: "Popular", emoji: "🎧", tone: "lavender" },
  { id: 2, name: "Classic everyday sneakers", category: "Fashion", price: 4200, seller: "The Style Hub", rating: "4.7", tag: "Bestseller", emoji: "👟", tone: "peach" },
  { id: 3, name: "Minimal ceramic table set", category: "Home & Living", price: 2800, seller: "Maua Home", rating: "4.9", tag: "Handpicked", emoji: "🏺", tone: "sage" },
  { id: 4, name: "Natural skincare essentials", category: "Beauty", price: 1950, seller: "Glow Naturally", rating: "4.6", tag: "Local favourite", emoji: "🧴", tone: "rose" },
  { id: 5, name: "Smart everyday wristwatch", category: "Electronics", price: 5600, seller: "Urban Tech", rating: "4.8", tag: "Trending", emoji: "⌚", tone: "blue" },
  { id: 6, name: "Handwoven market tote", category: "Fashion", price: 1600, seller: "Crafted by Wanjiku", rating: "5.0", tag: "Made locally", emoji: "👜", tone: "sand" }
];

const money = (amount: number) => new Intl.NumberFormat("en-KE", {
  style: "currency", currency: "KES", maximumFractionDigits: 0
}).format(amount);

export default function Home() {
  const [activeCategory, setActiveCategory] = useState("All");
  const [search, setSearch] = useState("");
  const [cartCount, setCartCount] = useState(0);
  const [menuOpen, setMenuOpen] = useState(false);

  const visibleProducts = useMemo(() => products.filter((product) => {
    const matchesCategory = activeCategory === "All" || product.category === activeCategory;
    const matchesSearch = (product.name + " " + product.seller + " " + product.category).toLowerCase().includes(search.toLowerCase());
    return matchesCategory && matchesSearch;
  }), [activeCategory, search]);

  return (
    <main>
      <div className="announcement">A better way to buy and sell. <span>Welcome to Connect.</span></div>
      <header className="site-header">
        <a className="brand" href="#" aria-label="Connect Marketplace home"><span className="brand-mark">C</span><span>connect<span className="brand-dot">.</span><small>MARKETPLACE</small></span></a>
        <button className="menu-toggle" onClick={() => setMenuOpen(!menuOpen)} aria-expanded={menuOpen} aria-label="Toggle navigation">☰</button>
        <nav className={menuOpen ? "nav-links open" : "nav-links"}>
          <a href="#discover" onClick={() => setMenuOpen(false)}>Discover</a>
          <a href="#how-it-works" onClick={() => setMenuOpen(false)}>How it works</a>
          <a href="#sell" onClick={() => setMenuOpen(false)}>Sell on Connect</a>
        </nav>
        <div className="header-actions"><button className="cart-button" aria-label={`Shopping bag with ${cartCount} items`}>Bag <span>{cartCount}</span></button><button className="sign-in">Sign in</button></div>
      </header>

      <section className="hero">
        <div className="hero-copy">
          <div className="eyebrow"><span className="eyebrow-line" /> YOUR MARKETPLACE, CONNECTED</div>
          <h1>Good finds.<br /><em>Great connections.</em></h1>
          <p>Discover products you’ll love from independent sellers. Shop with confidence and get your favourites delivered.</p>
          <div className="hero-actions"><a className="primary-button" href="#discover">Explore marketplace <span>↗</span></a><a className="text-link" href="#sell">Start selling <span>→</span></a></div>
          <div className="hero-proof"><div className="avatar-stack"><span>W</span><span>A</span><span>M</span></div><p><strong>Local sellers, real people.</strong><br />A marketplace built around trust.</p></div>
        </div>
        <div className="hero-art" aria-label="Illustration of shopping bags and products" role="img">
          <div className="art-orbit orbit-one" /><div className="art-orbit orbit-two" />
          <div className="art-note note-top">GOOD THINGS<br />LIVE HERE ✳</div>
          <div className="shopping-bag bag-back"><span>c.</span></div><div className="shopping-bag bag-front"><span>find<br />your<br />favourite.</span></div>
          <div className="art-product product-one">✿</div><div className="art-product product-two">◒</div><div className="art-product product-three">✦</div>
          <div className="art-note note-bottom">MADE TO<br />CONNECT.</div>
        </div>
      </section>

      <section className="trust-strip"><div><span>✳</span> Discover independent sellers</div><div><span>↗</span> Convenient delivery</div><div><span>♡</span> Ratings you can trust</div></section>

      <section className="discover section-wrap" id="discover">
        <div className="section-heading"><div><div className="eyebrow">THE GOOD STUFF</div><h2>Find your next <em>favourite.</em></h2><p>Thoughtful finds from sellers worth knowing.</p></div><div className="search-box"><span>⌕</span><input value={search} onChange={(event) => setSearch(event.target.value)} placeholder="Search products or sellers..." aria-label="Search products or sellers" /></div></div>
        <div className="category-row">{categories.map((category) => <button key={category} onClick={() => setActiveCategory(category)} className={activeCategory === category ? "category active" : "category"}>{category}</button>)}</div>
        <div className="product-grid">{visibleProducts.map((product) => <article className="product-card" key={product.id}><div className={`product-visual ${product.tone}`}><span className="product-tag">{product.tag}</span><span className="product-emoji">{product.emoji}</span><button className="heart-button" aria-label={`Save ${product.name}`}>♡</button></div><div className="product-info"><div className="product-meta"><span>{product.category}</span><span>★ {product.rating}</span></div><h3>{product.name}</h3><p className="seller-name">Sold by {product.seller}</p><div className="product-bottom"><strong>{money(product.price)}</strong><button onClick={() => setCartCount((count) => count + 1)} aria-label={`Add ${product.name} to bag`}>+</button></div></div></article>)}</div>
        {visibleProducts.length === 0 && <div className="empty-state">No matches yet. Try another search or category.</div>}
        <p className="demo-note">Preview products and sellers shown for demonstration.</p>
      </section>

      <section className="seller-banner" id="sell"><div><div className="eyebrow">HAVE SOMETHING TO SELL?</div><h2>Your business deserves<br /><em>to be discovered.</em></h2><p>Set up your shop, meet new customers and grow your business with Connect.</p><a href="mailto:hello@connectmarketplace.example" className="light-button">Become a seller <span>↗</span></a></div><div className="seller-stamp">YOUR<br />SHOP.<br /><span>YOUR<br />STORY.</span></div></section>

      <section className="how-section section-wrap" id="how-it-works"><div className="eyebrow">SIMPLE BY DESIGN</div><h2>Good things happen when<br /><em>we connect.</em></h2><div className="steps"><div><span>01</span><h3>Discover</h3><p>Explore products and meet independent sellers.</p></div><div><span>02</span><h3>Shop with confidence</h3><p>Compare details, read seller ratings and choose what you love.</p></div><div><span>03</span><h3>Get it delivered</h3><p>Follow your order from checkout to your doorstep.</p></div></div></section>

      <footer><a className="brand footer-brand" href="#"><span className="brand-mark">C</span><span>connect<span className="brand-dot">.</span><small>MARKETPLACE</small></span></a><p>Bringing buyers, sellers and good finds together.</p><span>© {new Date().getFullYear()} Connect Marketplace</span></footer>
    </main>
  );
}