import Link from "next/link";

export default function TermsPage() {
  return (
    <main className="min-h-screen bg-obsidian px-5 py-20 text-platinum sm:px-8">
      <section className="mx-auto max-w-3xl rounded-[8px] border border-white/10 bg-white/5 p-8 backdrop-blur-xl">
        <p className="text-sm font-bold uppercase text-vaultGold">VaultX</p>
        <h1 className="mt-3 text-4xl font-black">Terms of Use</h1>
        <p className="mt-5 leading-8 text-platinum/65">
          These preview terms describe the expected use of VaultX, including
          daily reward interactions, virtual crystal balances, VIP membership
          presentation, and responsible access to optional sponsor uplinks.
        </p>
        <p className="mt-4 leading-8 text-platinum/65">
          Production releases should replace this text with final legal terms
          covering purchases, subscriptions, eligibility, and platform-specific
          requirements.
        </p>
        <Link href="/" className="mt-8 inline-block text-vaultGold">
          Back to VaultX
        </Link>
      </section>
    </main>
  );
}
