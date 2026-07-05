import type { Metadata } from "next";
import { VaultXLanding } from "@/components/vaultx-landing";

export async function generateMetadata(): Promise<Metadata> {
  const title = "VaultX | Premium Daily Reward Experience";
  const description =
    "VaultX blends daily rewards, precision mini-games, holographic collections, and VIP progression into a luxury fintech-game experience.";

  return {
    title,
    description,
    openGraph: {
      title,
      description,
      url: "https://vaultx.app",
      siteName: "VaultX",
      type: "website",
      images: [
        {
          url: "/og-vaultx.png",
          width: 1200,
          height: 630,
          alt: "VaultX Premium Daily Reward Experience",
        },
      ],
    },
    twitter: {
      card: "summary_large_image",
      title,
      description,
      images: ["/og-vaultx.png"],
    },
  };
}

export default function Page() {
  return <VaultXLanding />;
}
