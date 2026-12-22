import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // Dockerfile.vps sets this to get a small self-contained server build.
  output: process.env.NEXT_STANDALONE === "1" ? "standalone" : undefined,
};

export default nextConfig;
