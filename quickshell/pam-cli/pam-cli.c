#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <pwd.h>
#include <sys/resource.h>
#include <security/pam_appl.h>

/* Minimal PAM password verifier used by the Quickshell lockscreen.
 *
 * Reads one line (the password) from stdin and authenticates that user
 * against PAM service "login" (the same stack hyprlock uses). Exits 0 on
 * success, non-zero on failure.
 *
 * It must run setuid root: /etc/shadow is root-only, so a non-root process
 * cannot verify a password (the same reason su/sudo are setuid). It takes no
 * arguments, executes nothing, and reads the secret from stdin (not argv/env)
 * so it does not leak via `ps`. It authenticates the real uid (getuid), not
 * the effective uid, so a setuid root copy still checks the invoking user.
 */
static int pam_conv_fn(int num, const struct pam_message **msg,
                      struct pam_response **resp, void *data)
{
    const char *password = data;
    struct pam_response *r = calloc(num, sizeof(struct pam_response));
    if (!r)
        return PAM_BUF_ERR;

    for (int i = 0; i < num; i++) {
        switch (msg[i]->msg_style) {
        case PAM_PROMPT_ECHO_OFF:
        case PAM_PROMPT_ECHO_ON:
            r[i].resp = strdup(password ? password : "");
            r[i].resp_retcode = PAM_SUCCESS;
            break;
        case PAM_ERROR_MSG:
        case PAM_TEXT_INFO:
            r[i].resp = NULL;
            r[i].resp_retcode = PAM_SUCCESS;
            break;
        default:
            r[i].resp = NULL;
            r[i].resp_retcode = PAM_CONV_ERR;
            break;
        }
    }
    *resp = r;
    return PAM_SUCCESS;
}

int main(void)
{
    struct rlimit rl = { 0, 0 };
    setrlimit(RLIMIT_CORE, &rl); /* no core dumps containing the password */

    struct passwd *pw = getpwuid(getuid()); /* real uid, not euid (setuid root) */
    const char *user = pw ? pw->pw_name : getenv("USER");

    char *password = NULL;
    size_t cap = 0;
    ssize_t n = getline(&password, &cap, stdin);
    if (n < 0) { free(password); return 1; }
    while (n > 0 && (password[n - 1] == '\n' || password[n - 1] == '\r'))
        password[--n] = '\0';
    if (n == 0) { free(password); return 1; } /* reject empty/nullok passwords */

    struct pam_conv pamc = { .conv = pam_conv_fn, .appdata_ptr = password };
    pam_handle_t *pamh = NULL;
    int ret = pam_start("login", user ? user : "", &pamc, &pamh);
    if (ret == PAM_SUCCESS)
        ret = pam_authenticate(pamh, 0);
    int ok = (ret == PAM_SUCCESS);
    if (pamh)
        pam_end(pamh, ok ? PAM_SUCCESS : ret);

    explicit_bzero(password, cap);
    free(password);
    return ok ? 0 : 1;
}