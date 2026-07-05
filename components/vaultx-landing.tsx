"use client";

import Link from "next/link";
import { motion, useScroll, useTransform } from "framer-motion";
import { useState } from "react";

const navItems = [
  { label: "Experience", href: "#experience" },
  { label: "Features", href: "#features" },
  { label: "Vault Pass", href: "#vault-pass" },
];

const features = [
  {
    title: "Dig Zone",
    kicker: "Crystal Fracturer",
    body: "Programmatic 3D crystals, haptic weak points, and reward-core reveal moments turn daily energy into a cinematic ritual.",
  },
  {
    title: "Holographic Collection",
    kicker: "Artifact Gallery",
    body: "Tilt-reactive cards, metallic foil glare, and rarity auras make every collected item feel physical and rare.",
  },
  {
    title: "Vault Pass",
    kicker: "VIP Layer",
    body: "A black-card membership surface with premium boosts, gold themes, and luxury reward progression.",
  },
];

export function VaultXLanding() {
  const [menuOpen, setMenuOpen] = useState(false);
  const { scrollYProgress } = useScroll();
  const phoneY = useTransform(scrollYProgress, [0, 0.65], [0, 92]);
  const phoneRotate = useTransform(scrollYProgress, [0, 0.65], [-8, 5]);

  return (
    <main className="min-h-screen overflow-hidden bg-obsidian text-platinum">
      <div className="pointer-events-none fixed inset-0 -z-10 bg-[radial-gradient(circle_at_60%_8%,rgba(30,58,138,0.28),transparent_34rem),radial-gradient(circle_at_78%_54%,rgba(212,175,55,0.12),transparent_26rem),linear-gradient(135deg,#030303_0%,#050816_50%,#030303_100%)]" />
      <div className="vault-grid pointer-events-none fixed inset-0 -z-10 opacity-40" />

      <SiteHeader menuOpen={menuOpen} setMenuOpen={setMenuOpen} />

      <section
        id="experience"
        className="relative flex min-h-screen items-center px-5 pt-28 sm:px-8 lg:px-12"
      >
        <motion.div
          aria-hidden
          className="absolute left-1/2 top-1/2 h-[34rem] w-[34rem] -translate-x-1/2 -translate-y-1/2 rounded-full border border-vaultGold/10 bg-[conic-gradient(from_120deg,rgba(212,175,55,0.2),rgba(37,99,235,0.2),rgba(3,3,3,0),rgba(212,175,55,0.2))] blur-3xl"
          animate={{ rotate: 360, scale: [1, 1.06, 1] }}
          transition={{
            rotate: { duration: 30, repeat: Infinity, ease: "linear" },
            scale: { duration: 7, repeat: Infinity, ease: "easeInOut" },
          }}
        />

        <div className="mx-auto grid w-full max-w-7xl items-center gap-12 lg:grid-cols-[1.04fr_0.96fr]">
          <motion.div
            initial={{ opacity: 0, y: 28 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.9, ease: [0.22, 1, 0.36, 1] }}
            className="relative z-10 max-w-4xl"
          >
            <p className="mb-5 inline-flex rounded-full border border-white/10 bg-white/5 px-4 py-2 text-sm font-semibold text-vaultGold backdrop-blur-xl">
              Premium Daily Reward Experience
            </p>
            <h1 className="max-w-5xl bg-gradient-to-br from-vaultGold via-[#FFF3C4] to-platinum bg-clip-text text-[52px] font-black leading-[0.96] tracking-normal text-transparent sm:text-[72px] lg:text-[96px]">
              Unlock Your Daily Vault
            </h1>
            <p className="mt-7 max-w-2xl text-lg leading-8 text-platinum/68 sm:text-xl">
              A luxury reward ritual where safe cracking, crystal excavation,
              holographic collecting, and VIP progression meet in one cinematic
              mobile experience.
            </p>

            <div className="mt-9 flex flex-col gap-4 sm:flex-row">
              <StoreButton eyebrow="Download on the" label="App Store" />
              <StoreButton eyebrow="Get it on" label="Google Play" />
            </div>
          </motion.div>

          <motion.div
            style={{ y: phoneY, rotateY: phoneRotate }}
            className="relative z-10 mx-auto h-[560px] w-full max-w-[390px] [perspective:1200px] max-lg:h-[460px]"
          >
            <PhoneMockup />
          </motion.div>
        </div>
      </section>

      <section className="px-5 py-24 sm:px-8 lg:px-12">
        <div className="mx-auto grid max-w-7xl gap-8 lg:grid-cols-[0.82fr_1.18fr]">
          <FadeUp className="flex flex-col justify-center">
            <p className="mb-4 text-sm font-bold uppercase text-vaultGold">
              Built for the dopamine moment
            </p>
            <h2 className="text-4xl font-black leading-tight text-platinum sm:text-5xl">
              Every tap feels rare, precise, and earned.
            </h2>
            <p className="mt-5 text-lg leading-8 text-platinum/62">
              VaultX turns daily rewards into tactile gameplay: haptic dials,
              glowing fractures, odometer reveals, and glass interfaces that
              feel closer to a premium device than a casual app.
            </p>
          </FadeUp>

          <FadeUp className="grid gap-4 sm:grid-cols-3" id="features">
            {features.map((feature) => (
              <FeatureCard key={feature.title} {...feature} />
            ))}
          </FadeUp>
        </div>
      </section>

      <section id="vault-pass" className="px-5 py-24 sm:px-8 lg:px-12">
        <FadeUp className="mx-auto max-w-7xl rounded-[8px] border border-white/10 bg-white/5 p-8 shadow-vault-gold backdrop-blur-xl sm:p-12">
          <div className="grid items-center gap-10 lg:grid-cols-[1fr_0.9fr]">
            <div>
              <p className="text-sm font-bold uppercase text-vaultGold">
                Vault Pass
              </p>
              <h2 className="mt-4 text-4xl font-black leading-tight text-platinum sm:text-5xl">
                The black-card tier for daily reward power users.
              </h2>
              <p className="mt-5 max-w-2xl text-lg leading-8 text-platinum/62">
                Unlock daily vault boosts, rare collection themes, and premium
                crystal multipliers inside an obsidian-and-gold VIP layer.
              </p>
            </div>
            <div className="rounded-[8px] border border-vaultGold/25 bg-gradient-to-br from-vaultGold/18 to-white/[0.03] p-5 shadow-vault-gold backdrop-blur-xl">
              <div className="h-48 rounded-[8px] border border-vaultGold/35 bg-[linear-gradient(135deg,#020202,#0B0B0C_45%,#2A210A)] p-6 shadow-2xl">
                <div className="flex h-full flex-col justify-between">
                  <span className="text-sm font-bold text-vaultGold">
                    VAULT PASS
                  </span>
                  <div>
                    <div className="mb-4 h-8 w-12 rounded border border-vaultGold/40 bg-vaultGold/20" />
                    <p className="text-2xl font-black text-platinum">
                      Black Card Access
                    </p>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </FadeUp>
      </section>

      <SiteFooter />
    </main>
  );
}

function SiteHeader({
  menuOpen,
  setMenuOpen,
}: {
  menuOpen: boolean;
  setMenuOpen: (open: boolean) => void;
}) {
  return (
    <header className="fixed left-0 right-0 top-0 z-50 px-5 py-4 sm:px-8 lg:px-12">
      <div className="mx-auto flex max-w-7xl items-center justify-between rounded-[8px] border border-white/10 bg-black/35 px-4 py-3 backdrop-blur-2xl">
        <Link href="/" className="text-lg font-black text-platinum">
          Vault<span className="text-vaultGold">X</span>
        </Link>
        <nav className="hidden items-center gap-8 text-sm font-semibold text-platinum/68 md:flex">
          {navItems.map((item) => (
            <a key={item.href} href={item.href} className="hover:text-vaultGold">
              {item.label}
            </a>
          ))}
        </nav>
        <button
          type="button"
          aria-label="Open menu"
          aria-expanded={menuOpen}
          onClick={() => setMenuOpen(!menuOpen)}
          className="flex h-10 w-10 items-center justify-center rounded-[8px] border border-white/10 bg-white/5 backdrop-blur-xl md:hidden"
        >
          <span className="flex flex-col gap-1.5">
            <span className="h-0.5 w-5 rounded bg-platinum" />
            <span className="h-0.5 w-5 rounded bg-vaultGold" />
          </span>
        </button>
      </div>
      {menuOpen ? (
        <motion.nav
          initial={{ opacity: 0, y: -8 }}
          animate={{ opacity: 1, y: 0 }}
          className="mx-auto mt-3 flex max-w-7xl flex-col gap-2 rounded-[8px] border border-white/10 bg-black/55 p-3 backdrop-blur-2xl md:hidden"
        >
          {navItems.map((item) => (
            <a
              key={item.href}
              href={item.href}
              onClick={() => setMenuOpen(false)}
              className="rounded-[8px] px-4 py-3 text-sm font-bold text-platinum/75 hover:bg-white/5 hover:text-vaultGold"
            >
              {item.label}
            </a>
          ))}
        </motion.nav>
      ) : null}
    </header>
  );
}

function StoreButton({ eyebrow, label }: { eyebrow: string; label: string }) {
  return (
    <motion.a
      href="#"
      whileHover={{ y: -3, scale: 1.015 }}
      whileTap={{ scale: 0.98 }}
      className="group relative overflow-hidden rounded-[8px] border border-white/10 bg-white/5 px-6 py-4 shadow-vault-blue backdrop-blur-xl transition-colors hover:border-vaultGold/55"
    >
      <span className="absolute inset-0 opacity-0 transition-opacity duration-300 group-hover:opacity-100">
        <span className="absolute inset-x-6 top-0 h-px bg-gradient-to-r from-transparent via-vaultGold to-transparent" />
      </span>
      <span className="block text-xs font-bold uppercase text-platinum/48">
        {eyebrow}
      </span>
      <span className="block text-xl font-black text-platinum">{label}</span>
    </motion.a>
  );
}

function PhoneMockup() {
  return (
    <div className="absolute inset-0 flex items-center justify-center">
      <div className="relative h-[520px] w-[260px] rotate-[-5deg] rounded-[42px] border border-white/15 bg-[#07080C] p-3 shadow-[0_40px_120px_rgba(37,99,235,0.28),0_0_80px_rgba(212,175,55,0.14)] max-lg:h-[430px] max-lg:w-[216px]">
        <div className="absolute left-1/2 top-3 h-5 w-24 -translate-x-1/2 rounded-full bg-black" />
        <div className="h-full overflow-hidden rounded-[32px] border border-white/10 bg-[radial-gradient(circle_at_50%_20%,rgba(37,99,235,0.36),transparent_13rem),linear-gradient(180deg,#060B18,#030303)]">
          <div className="p-5 pt-12">
            <div className="mb-5 h-16 rounded-[8px] border border-vaultGold/25 bg-white/5 p-3 backdrop-blur-xl">
              <div className="mb-2 h-2 w-16 rounded bg-vaultGold/70" />
              <div className="h-6 rounded bg-white/10" />
            </div>
            <div className="mx-auto mb-8 h-40 w-40 rounded-full border border-vaultGold/25 bg-[conic-gradient(from_90deg,rgba(212,175,55,0.42),rgba(37,99,235,0.44),rgba(255,255,255,0.08),rgba(212,175,55,0.42))] shadow-vault-gold" />
            <div className="grid grid-cols-2 gap-3">
              {[0, 1, 2, 3].map((item) => (
                <div
                  key={item}
                  className="h-20 rounded-[8px] border border-white/10 bg-white/[0.045] backdrop-blur-xl"
                />
              ))}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

function FeatureCard({
  title,
  kicker,
  body,
}: {
  title: string;
  kicker: string;
  body: string;
}) {
  return (
    <motion.article
      whileHover={{ y: -8 }}
      transition={{ duration: 0.25, ease: "easeOut" }}
      className="min-h-80 rounded-[8px] border border-white/10 bg-white/5 p-6 backdrop-blur-xl transition-colors hover:border-darkGold/80 hover:shadow-vault-gold"
    >
      <div className="mb-8 h-12 w-12 rounded-[8px] border border-vaultGold/25 bg-gradient-to-br from-vaultGold/25 to-electricNavy/20 shadow-vault-blue" />
      <p className="text-sm font-bold uppercase text-vaultGold">{kicker}</p>
      <h3 className="mt-3 text-2xl font-black text-platinum">{title}</h3>
      <p className="mt-4 leading-7 text-platinum/60">{body}</p>
    </motion.article>
  );
}

function FadeUp({
  children,
  className,
  id,
}: {
  children: React.ReactNode;
  className?: string;
  id?: string;
}) {
  return (
    <motion.div
      id={id}
      initial={{ opacity: 0, y: 36 }}
      whileInView={{ opacity: 1, y: 0 }}
      viewport={{ once: true, margin: "-80px" }}
      transition={{ duration: 0.72, ease: [0.22, 1, 0.36, 1] }}
      className={className}
    >
      {children}
    </motion.div>
  );
}

function SiteFooter() {
  return (
    <footer className="border-t border-white/10 px-5 py-10 sm:px-8 lg:px-12">
      <div className="mx-auto flex max-w-7xl flex-col gap-5 text-sm text-platinum/52 sm:flex-row sm:items-center sm:justify-between">
        <p>© 2026 VaultX. Premium Daily Reward Experience.</p>
        <div className="flex gap-5">
          <Link href="/privacy" className="hover:text-vaultGold">
            Privacy Policy
          </Link>
          <Link href="/terms" className="hover:text-vaultGold">
            Terms of Use
          </Link>
        </div>
      </div>
    </footer>
  );
}
