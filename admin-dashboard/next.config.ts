import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // Turbopack native bindings not available on this platform; use Webpack
  experimental: {},
};

export default nextConfig;
