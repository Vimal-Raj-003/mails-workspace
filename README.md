# VIMS Enterprise — Self-Hosted Workspace (`mails-workspace`)

Lightweight, zero-subscription Zoho Workplace alternative powered by **Nextcloud + SnappyMail**, connected to your **BillionMail** mail server (`mail.vimsenterprise.com`).

## Included Workspace Apps
- **Mail (SnappyMail):** Inbox, Sent, Drafts, Templates, Spam, Trash, Contacts, Signatures — connected to BillionMail (`mail.vimsenterprise.com`) via IMAP/SMTP.
- **WorkDrive (Nextcloud Files):** Team file storage & sharing.
- **Writer (Nextcloud Text):** Lightweight collaborative document editor.
- **Calendar & Contacts:** Scheduling and shared address books.
- **Tasks & Notes:** To-Do lists and quick notes.
- **Cliq (Nextcloud Talk):** Team chat and quick calls.
- **Meeting:** One-click Jitsi Meet (`https://meet.jit.si/vimsenterprise-meeting`) in the top navigation bar.

## Quick Deploy
```bash
git clone https://github.com/Vimal-Raj-003/mails-workspace.git
cd mails-workspace
chmod +x deploy.sh
./deploy.sh
```

## BillionMail Connection Details
- **Domain:** `vimsenterprise.com`
- **IMAP Server:** `mail.vimsenterprise.com` (Port `993`, SSL/TLS)
- **SMTP Server:** `mail.vimsenterprise.com` (Port `465`, SSL/TLS or `587`, STARTTLS)

> **Security Note:** Never commit `.env` or API keys to Git. `.env` is excluded via `.gitignore`.
