
"use client";

import { useEffect, useState, FormEvent } from "react";
import Image from "next/image";
import styles from "./page.module.css";

function LockIcon() {
  return (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <rect x="5" y="10" width="14" height="11" rx="2" />
      <path d="M8 10V7a4 4 0 0 1 8 0v3" />
      <path d="M12 14v3" />
    </svg>
  );
}

function EyeIcon({ hidden }: { hidden: boolean }) {
  return (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      {hidden ? (
        <>
          <path d="M2.5 12s3.5-6 9.5-6 9.5 6 9.5 6-3.5 6-9.5 6-9.5-6-9.5-6Z" />
          <circle cx="12" cy="12" r="2.5" />
        </>
      ) : (
        <>
          <path d="m3 3 18 18" />
          <path d="M10.6 6.2A10.7 10.7 0 0 1 12 6c6 0 9.5 6 9.5 6a15 15 0 0 1-3 3.5" />
          <path d="M6.2 6.2C3.8 7.8 2.5 12 2.5 12s3.5 6 9.5 6c1.3 0 2.4-.3 3.4-.8" />
        </>
      )}
    </svg>
  );
}

function ConfirmIcon() {
  return (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <path d="M4.5 7.5A8 8 0 1 1 4 15" />
      <path d="M4.5 3.5v4h4" />
      <path d="M12 8v4l2.5 1.5" />
    </svg>
  );
}

export default function MobileResetPasswordPage() {
  const [token, setToken] = useState("");
  const [password, setPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");

  const [showPassword, setShowPassword] = useState(false);
  const [showConfirm, setShowConfirm] = useState(false);

  const [loading, setLoading] = useState(false);
  const [message, setMessage] = useState("");
  const [success, setSuccess] = useState(false);

  useEffect(() => {
    const params = new URLSearchParams(window.location.search);
    setToken(params.get("token") || "");
  }, []);

  async function handleSubmit(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();

    setMessage("");
    setSuccess(false);

    if (!token) {
      setMessage("Token reset tidak ditemukan. Silakan minta tautan baru.");
      return;
    }

    if (password.length < 8) {
      setMessage("Kata sandi minimal 8 karakter.");
      return;
    }

    if (password !== confirmPassword) {
      setMessage("Konfirmasi kata sandi tidak cocok.");
      return;
    }

    setLoading(true);

    try {
      const baseUrl = process.env.NEXT_PUBLIC_API_BASE_URL;

      if (!baseUrl) {
        throw new Error("Konfigurasi alamat backend belum tersedia.");
      }

      const response = await fetch(
        `${baseUrl}/api/auth/reset-password`,
        {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            token,
            newPassword: password,
            confirmPassword,
          }),
        }
      );

      const data = await response.json();

      if (!response.ok || !data.success) {
        throw new Error(
          data.message || "Gagal memperbarui kata sandi."
        );
      }

      setSuccess(true);
      setMessage("Kata sandi berhasil diperbarui. Silakan login kembali.");

      setPassword("");
      setConfirmPassword("");
    } catch (error) {
      setMessage(
        error instanceof Error
          ? error.message
          : "Terjadi kesalahan. Silakan coba lagi."
      );
    } finally {
      setLoading(false);
    }
  }

  return (
    <main className={styles.page}>
      <section className={styles.screen}>
        {/* Ornamen dekorasi */} 
<span className={`${styles.ornament} ${styles.topBlue}`} />
<span className={`${styles.ornament} ${styles.topOrange}`} />
<span className={`${styles.ornament} ${styles.leftOrange}`} />
<span className={`${styles.ornament} ${styles.rightBlue}`} />
<span className={`${styles.ornament} ${styles.bottomBlue}`} />
<span className={`${styles.ornament} ${styles.bottomRightBlue}`} />


        <div className={styles.content}>
          {/* Logo IncluNiv */}
          <div className={styles.logo}>
            <span>Inclu</span>
            <span className={styles.logoOrange}>Niv</span>
          </div>

          {/* Ilustrasi asli Flutter */}
          <div className={styles.illustration}>
            <Image
              src="/images/landing_illustration.png"
              alt="Ilustrasi IncluNiv"
              width={400}
              height={400}
              priority
              className={styles.illustrationImage}
            />
          </div>

          <h1>Masukan Password terbaru</h1>

          <form onSubmit={handleSubmit} className={styles.form}>
            {/* Password baru */}
            <label htmlFor="password">Sandi Terbaru</label>

            <div className={styles.inputWrapper}>
              <span className={styles.inputIcon}>
                <LockIcon />
              </span>

              <input
                id="password"
                type={showPassword ? "text" : "password"}
                placeholder="Minimal 8 karakter"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                minLength={8}
                required
                disabled={!token || success}
                autoComplete="new-password"
              />

              <button
                type="button"
                className={styles.eyeButton}
                onClick={() => setShowPassword(!showPassword)}
                aria-label={showPassword ? "Sembunyikan sandi" : "Lihat sandi"}
              >
                <EyeIcon hidden={!showPassword} />
              </button>
            </div>

            {/* Konfirmasi password */}
            <label htmlFor="confirmPassword">
              Konfirmasi Password
            </label>

            <div className={styles.inputWrapper}>
              <span className={styles.inputIcon}>
                <ConfirmIcon />
              </span>

              <input
                id="confirmPassword"
                type={showConfirm ? "text" : "password"}
                placeholder="Masukkan kembali sandi"
                value={confirmPassword}
                onChange={(e) => setConfirmPassword(e.target.value)}
                minLength={8}
                required
                disabled={!token || success}
                autoComplete="new-password"
              />

              <button
                type="button"
                className={styles.eyeButton}
                onClick={() => setShowConfirm(!showConfirm)}
                aria-label={showConfirm ? "Sembunyikan sandi" : "Lihat sandi"}
              >
                <EyeIcon hidden={!showConfirm} />
              </button>
            </div>

            {/* Pesan status */}
            {message && (
              <div
                role="alert"
                className={
                  success
                    ? styles.messageSuccess
                    : styles.messageError
                }
              >
                {message}
              </div>
            )}

            {/* Tombol simpan */}
            {success ? (
              <button
                type="button"
                className={styles.submitButton}
                onClick={() => {
                  window.location.href = "/";
                }}
              >
                Selesai
              </button>
            ) : (
              <button
                type="submit"
                className={styles.submitButton}
                disabled={loading || !token}
              >
                {loading ? "Menyimpan..." : "Simpan"}
              </button>
            )}
          </form>
        </div>
      </section>
    </main>
  );
}
