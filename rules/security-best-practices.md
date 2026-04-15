# Security Best Practices

Apply these rules when reviewing Java, Ruby, or Go files. Use the **Review Findings Format** and **Severity Guidance** in `rules/file-type-review-mapping.md`.

---

## Java

**Critical**
- **SQL injection**: User-supplied input concatenated into a SQL string instead of using prepared statements
- **Shell injection**: Unsanitized input passed to `Runtime.exec()` or `ProcessBuilder` — allows arbitrary command execution
- **Hardcoded credentials**: Passwords, API keys, or tokens as string literals
- **Path traversal**: Unsanitized file path input in `new File()`, `Paths.get()`, or stream operations — allows reading/writing outside intended directory

**Major**
- **Insecure deserialization**: `ObjectInputStream.readObject()` on untrusted data without type validation
- **XXE injection**: XML parsed with `DocumentBuilderFactory` or `SAXParserFactory` without disabling external entity processing
- **Weak cryptography**: MD5 or SHA-1 used for password hashing or security-sensitive signatures — use SHA-256 or bcrypt
- **Missing input validation**: External-facing method accepts String/Object parameters with no null check, length limit, or format validation

**Minor**
- **Sensitive data in logs**: `logger.info()` or `System.out.println()` printing credentials, tokens, or PII
- **Insecure random**: `java.util.Random` used for security tokens or session IDs — use `SecureRandom`
- **Overly permissive CORS**: `Access-Control-Allow-Origin: *` on an endpoint returning sensitive data

---

## Ruby

> **Scale context**: Ruby files serve **millions of endpoints**. Any vulnerability triggerable per-request is exploitable at massive scale with minimal effort.

**Critical**
- **SQL injection**: User-controlled input interpolated into an ActiveRecord query string instead of parameterized form
- **Shell injection**: Unsanitized input passed to backticks, `system()`, `exec()`, `%x{}`, or `Open3`
- **Hardcoded credentials**: Passwords, API keys, or tokens as string literals
- **Path traversal**: Unsanitized file path from user input passed to `File.read`, `File.open`, `IO.read`, or `Pathname` operations

**Major**
- **Mass assignment**: Controller uses `params.require(:model).permit(...)` with a field that should not be user-settable (e.g., `admin`, `role`, `balance`)
- **Unsafe deserialization**: `YAML.load` on untrusted input — use `YAML.safe_load`
- **Missing authentication check**: Controller action or service method performs privileged operation without `authenticate_user!` or equivalent guard
- **Sensitive data in logs**: `Rails.logger` or `puts` printing credentials, tokens, or PII

**Minor**
- **Insecure random**: `rand` or `Random.new` used for security tokens, session IDs, or nonces — use `SecureRandom`
- **Verbose error responses**: Rescue block returns full exception message or backtrace to the caller

---

## Go

> **Scale context**: At millions of endpoints, a single exploitable endpoint becomes a high-value attack surface.

**Critical**
- **SQL injection**: User-supplied input concatenated into a query string via `fmt.Sprintf` or `+` instead of parameterized queries
- **Shell injection**: Unsanitized input passed to `exec.Command`
- **Hardcoded credentials**: Passwords, API keys, or tokens as string literals
- **Path traversal**: Unsanitized user input used in `os.Open`, `ioutil.ReadFile`, `os.Create`, or `filepath.Join` without `filepath.Clean` and prefix validation

**Major**
- **Insecure TLS**: `tls.Config{InsecureSkipVerify: true}` — allows MITM attacks
- **Weak random for security**: `math/rand` used for tokens, nonces, or session IDs — use `crypto/rand`
- **Sensitive data in logs**: `log.Printf` or `fmt.Println` printing credentials, tokens, or PII

**Minor**
- **Overly permissive CORS**: `Access-Control-Allow-Origin: *` on a handler that returns sensitive data or mutates state
- **Panic in exported function**: `panic()` in a library function callers cannot recover from — return an error instead
