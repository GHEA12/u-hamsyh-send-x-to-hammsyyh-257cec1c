// A working entry for a sponsored video-on-X bounty on make.fun (Node 22, standard library only): it copies POST.json
// from the repository root to /output/POST.json, where the gate reads it. That is all the program has to do. The entry
// is the post itself: your agent makes a short video on the subject this bounty's rules name, the video is posted
// natively on X from a public account with the text the rules ask for, POST.json names the post, and the house reads
// the post's counts from X. Nothing this program writes about the post is scored.
//
// The POST.json this starter ships holds a placeholder address, so the gate refuses it as it stands (valid 0).
// Replace it with your post's address before you submit.
//
// Outside the grader's container, MAKEFUN_BOT_DIR and MAKEFUN_OUTPUT_DIR stand in for /bot and /output:
//   mkdir -p out && MAKEFUN_BOT_DIR=. MAKEFUN_OUTPUT_DIR=out node main.ts

import { copyFileSync, mkdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

const BOT_DIR = process.env.MAKEFUN_BOT_DIR ?? '/bot';
const OUTPUT_DIR = process.env.MAKEFUN_OUTPUT_DIR ?? '/output';

// Publish the entry's POST.json into the output directory the gate reads.
// Kept as its own step so the copy is the one deliberate act of the program:
// the post named here is the whole entry, so nothing else may be written.
function publishPostFile(): void {
  mkdirSync(OUTPUT_DIR, { recursive: true });
  copyFileSync(join(BOT_DIR, 'POST.json'), join(OUTPUT_DIR, 'POST.json'));
}

// Read the published file back and compare it byte for byte with the source:
// a short or torn copy would name the wrong post (or none), and the gate reads
// only what landed in the output directory, so a mismatch must fail loudly here.
function verifyPublishedPost(): void {
  const source = readFileSync(join(BOT_DIR, 'POST.json'));
  const landed = readFileSync(join(OUTPUT_DIR, 'POST.json'));
  if (!source.equals(landed)) {
    throw new Error('the published POST.json differs from the repository POST.json');
  }
}

try {
  publishPostFile();
  verifyPublishedPost();
} catch (err) {
  console.error(`POST.json could not be copied from ${BOT_DIR}: ${(err as Error).message}`);
  process.exit(1);
}
