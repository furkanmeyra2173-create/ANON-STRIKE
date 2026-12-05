import { initializeApp } from "https://www.gstatic.com/firebasejs/10.14.1/firebase-app.js";
import {
  getAuth, createUserWithEmailAndPassword, signInWithEmailAndPassword,
  sendPasswordResetEmail, signOut, onAuthStateChanged
} from "https://www.gstatic.com/firebasejs/10.14.1/firebase-auth.js";
import { firebaseConfig } from "../firebase-config.js";

const statusBox = document.querySelector("#status");
const form = document.querySelector("#form");
const account = document.querySelector("#account");
const userBox = document.querySelector("#user");
const emailInput = document.querySelector("#email");
const passwordInput = document.querySelector("#password");
const registerButton = document.querySelector("#register");
const loginButton = document.querySelector("#login");
const resetButton = document.querySelector("#reset");
const logoutButton = document.querySelector("#logout");

function status(message) { statusBox.textContent = message; }
function credentials() {
  const email = emailInput.value.trim();
  const password = passwordInput.value;
  if (!email) throw new Error("E-posta adresini yaz.");
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) throw new Error("E-posta biçimi geçersiz.");
  if (password.length < 6) throw new Error("Şifre en az 6 karakter olmalı.");
  return { email, password };
}
async function run(action) {
  for (const button of [registerButton, loginButton, resetButton, logoutButton]) button.disabled = true;
  try { await action(); }
  catch (error) {
    const code = error?.code || "";
    const messages = {
      "auth/email-already-in-use": "Bu e-posta zaten kayıtlı.",
      "auth/invalid-email": "E-posta adresi geçersiz.",
      "auth/invalid-credential": "E-posta veya şifre hatalı.",
      "auth/weak-password": "Şifre yeterince güçlü değil.",
      "auth/too-many-requests": "Çok fazla deneme yapıldı. Daha sonra tekrar dene.",
      "auth/network-request-failed": "İnternet bağlantısını kontrol et."
    };
    status(messages[code] || error.message || "İşlem başarısız.");
  } finally {
    for (const button of [registerButton, loginButton, resetButton, logoutButton]) button.disabled = false;
  }
}

let auth;
try {
  if (!firebaseConfig?.apiKey || firebaseConfig.apiKey === "YOUR_FIREBASE_WEB_API_KEY") {
    throw new Error("Firebase yapılandırması eksik. xash3d/firebase/firebase-config.example.js dosyasını firebase-config.js olarak kopyalayıp proje bilgilerini ekle.");
  }
  const app = initializeApp(firebaseConfig);
  auth = getAuth(app);
  status("Firebase hazır. Kayıt olabilir veya giriş yapabilirsin.");
} catch (error) {
  status(error.message);
}

registerButton.addEventListener("click", () => run(async () => {
  if (!auth) throw new Error("Önce Firebase yapılandırmasını tamamla.");
  const { email, password } = credentials();
  await createUserWithEmailAndPassword(auth, email, password);
  status("Hesap oluşturuldu ve giriş yapıldı.");
}));
loginButton.addEventListener("click", () => run(async () => {
  if (!auth) throw new Error("Önce Firebase yapılandırmasını tamamla.");
  const { email, password } = credentials();
  await signInWithEmailAndPassword(auth, email, password);
  status("Giriş başarılı.");
}));
resetButton.addEventListener("click", () => run(async () => {
  if (!auth) throw new Error("Önce Firebase yapılandırmasını tamamla.");
  const email = emailInput.value.trim();
  if (!email) throw new Error("Şifre sıfırlama bağlantısı için e-postanı yaz.");
  await sendPasswordResetEmail(auth, email);
  status("Şifre sıfırlama bağlantısı e-posta adresine gönderildi.");
}));
logoutButton.addEventListener("click", () => run(async () => {
  await signOut(auth);
  status("Oturum kapatıldı.");
}));

if (auth) onAuthStateChanged(auth, user => {
  form.style.display = user ? "none" : "block";
  account.style.display = user ? "block" : "none";
  userBox.textContent = user ? user.email : "";
  if (user) status("Oturum açık · UID: " + user.uid);
});
