package su.xash.engine

import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.os.Bundle
import android.view.Gravity
import android.view.ViewGroup
import android.widget.Button
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import com.google.firebase.FirebaseApp
import com.google.firebase.FirebaseOptions
import com.google.firebase.auth.FirebaseAuth

class LoginActivity : AppCompatActivity() {
    private lateinit var auth: FirebaseAuth
    private lateinit var email: EditText
    private lateinit var password: EditText
    private lateinit var status: TextView
    private lateinit var register: Button
    private lateinit var login: Button

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        if (!FirebaseApp.getApps(this).any { it.name == FirebaseApp.DEFAULT_APP_NAME }) {
            val options = FirebaseOptions.Builder()
                .setApiKey("AIzaSyD1mST1FeMTjRdpFCa2rZQTN10xgerEPdQ")
                .setApplicationId("1:419138378285:android:REPLACE_WITH_ANDROID_APP_ID")
                .setProjectId("anon-strike")
                .setGcmSenderId("419138378285")
                .setStorageBucket("anon-strike.firebasestorage.app")
                .build()
            FirebaseApp.initializeApp(this, options)
        }
        auth = FirebaseAuth.getInstance()

        if (auth.currentUser != null) {
            openGameLibrary()
            return
        }

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(dp(28), dp(28), dp(28), dp(28))
            setBackgroundColor(Color.rgb(13, 13, 17))
        }
        val title = TextView(this).apply {
            text = "ANON STRIKE"
            textSize = 30f
            setTextColor(Color.WHITE)
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
        }
        val subtitle = TextView(this).apply {
            text = "OYUNCU HESABI"
            textSize = 13f
            setTextColor(Color.LTGRAY)
            gravity = Gravity.CENTER
        }
        email = field("E-posta", false)
        password = field("Şifre (en az 6 karakter)", true)
        status = TextView(this).apply {
            text = "Hesabınla giriş yap veya yeni hesap oluştur."
            textSize = 13f
            setTextColor(Color.LTGRAY)
            gravity = Gravity.CENTER
        }
        register = actionButton("HESAP OLUŞTUR", true)
        login = actionButton("GİRİŞ YAP", false)

        root.addView(title, matchWrap())
        root.addView(subtitle, marginParams(0, 8, 0, 28))
        root.addView(email, marginParams(0, 0, 0, 12))
        root.addView(password, marginParams(0, 0, 0, 16))
        root.addView(register, marginParams(0, 0, 0, 10))
        root.addView(login, marginParams(0, 0, 0, 14))
        root.addView(status, matchWrap())
        setContentView(root)

        register.setOnClickListener { performAuth(create = true) }
        login.setOnClickListener { performAuth(create = false) }
    }

    private fun field(hintText: String, isPassword: Boolean): EditText =
        EditText(this).apply {
            hint = hintText
            textSize = 16f
            setSingleLine(true)
            setTextColor(Color.WHITE)
            setHintTextColor(Color.GRAY)
            setPadding(dp(14), dp(12), dp(14), dp(12))
            setBackgroundColor(Color.rgb(35, 35, 43))
            if (isPassword) inputType = android.text.InputType.TYPE_CLASS_TEXT or
                android.text.InputType.TYPE_TEXT_VARIATION_PASSWORD
            else inputType = android.text.InputType.TYPE_CLASS_TEXT or
                android.text.InputType.TYPE_TEXT_VARIATION_EMAIL_ADDRESS
            layoutParams = matchWrap()
        }

    private fun actionButton(label: String, primary: Boolean) = Button(this).apply {
        text = label
        isAllCaps = false
        textSize = 15f
        setTextColor(Color.WHITE)
        setBackgroundColor(if (primary) Color.rgb(205, 42, 59) else Color.rgb(54, 54, 64))
        layoutParams = matchWrap()
    }

    private fun performAuth(create: Boolean) {
        val mail = email.text.toString().trim()
        val pass = password.text.toString()
        if (!android.util.Patterns.EMAIL_ADDRESS.matcher(mail).matches()) {
            status.text = "Geçerli bir e-posta adresi yaz."
            return
        }
        if (pass.length < 6) {
            status.text = "Şifre en az 6 karakter olmalı."
            return
        }
        register.isEnabled = false
        login.isEnabled = false
        status.text = "Bağlanıyor..."
        val task = if (create) auth.createUserWithEmailAndPassword(mail, pass)
                   else auth.signInWithEmailAndPassword(mail, pass)
        task.addOnCompleteListener(this) { result ->
            register.isEnabled = true
            login.isEnabled = true
            if (result.isSuccessful) {
                status.text = "Giriş başarılı."
                openGameLibrary()
            } else {
                status.text = when (result.exception?.message) {
                    else -> result.exception?.localizedMessage ?: "İşlem başarısız."
                }
            }
        }
    }

    private fun openGameLibrary() {
        startActivity(Intent(this, MainActivity::class.java))
        finish()
    }

    private fun dp(value: Int): Int = (value * resources.displayMetrics.density).toInt()
    private fun matchWrap() = LinearLayout.LayoutParams(
        ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT
    )
    private fun marginParams(left: Int, top: Int, right: Int, bottom: Int) =
        LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT
        ).apply {
            setMargins(dp(left), dp(top), dp(right), dp(bottom))
        }
}
