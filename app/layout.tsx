import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Connect Marketplace | Shop local. Sell with confidence.",
  description: "Discover products from independent sellers, shop securely, and get your orders delivered with Connect Marketplace."
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}