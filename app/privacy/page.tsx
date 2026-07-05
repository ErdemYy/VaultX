import Link from "next/link";

export default function PrivacyPage() {
  return (
    <main className="min-h-screen bg-obsidian px-5 py-20 text-platinum sm:px-8">
      <section className="mx-auto max-w-3xl rounded-[8px] border border-white/10 bg-white/5 p-8 backdrop-blur-xl">
        <p className="text-sm font-bold uppercase text-vaultGold">VaultX</p>
        <h1 className="mt-3 text-4xl font-black">Privacy Policy</h1>
        <p className="mt-5 leading-8 text-platinum/65">
          VaultX respects user privacy. This preview page explains that account
          information, gameplay progress, reward activity, and device feedback
          preferences are used only to provide the premium reward experience,
          improve product reliability, and support security.
        </p>
        <p className="mt-4 leading-8 text-platinum/65">
          Production releases should connect this page to the final legal
          policy, including data retention, analytics, account deletion, and
          store compliance details.
        </p>
        <Link href="/" className="mt-8 inline-block text-vaultGold">
          Back to VaultX
        </Link>
      </section>
    </main>
  );
}
