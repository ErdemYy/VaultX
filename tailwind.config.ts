import type { Config } from "tailwindcss";

const config: Config = {
  content: [
    "./app/**/*.{js,ts,jsx,tsx,mdx}",
    "./components/**/*.{js,ts,jsx,tsx,mdx}",
  ],
  theme: {
    extend: {
      colors: {
        obsidian: "#030303",
        deepSpace: "#050816",
        vaultGold: "#D4AF37",
        darkGold: "#B8860B",
        platinum: "#F7F3E8",
        electricNavy: "#2563EB",
      },
      boxShadow: {
        "vault-blue": "0 0 44px rgba(37, 99, 235, 0.28)",
        "vault-gold": "0 0 42px rgba(212, 175, 55, 0.28)",
      },
    },
  },
  plugins: [],
};

export default config;
