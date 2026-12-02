# Bootstrap binary signature

The May bootstrap binary ran successfully but failed strict code-signature
verification. Its archive checksum matched the pinned release digest, disproving
transfer corruption. The build-time point that invalidated its linker signature
remained unproven.

The formula ad-hoc signs the installed binary and checks its deep strict
signature in `test do`. A fresh Homebrew install ran that signing step
automatically, passed verification, and retained working assembly and headless
execution.

Reference: [independent review](https://github.com/muhmi/homebrew-c64dev/pull/1#issuecomment-7355624094).
