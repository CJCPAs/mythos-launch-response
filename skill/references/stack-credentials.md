# Credential Security Reference

## Password Policy

- Minimum 16 characters
- Unique for every account
- Stored in password manager (Bitwarden recommended for SMBs, 1Password for teams needing admin features)
- Rotation: do NOT force routine password changes on people; change on compromise, sharing or staff departure (NIST SP 800-63B-4). Rotate API keys and shared admin passwords every 90 days. Follow a contract or insurer that requires more

## MFA Priority Order

1. Email (master key to all other accounts)
2. Password manager (keys to the kingdom)
3. Banking and financial
4. Cloud and hosting
5. Domain registrar
6. Everything else

Methods ranked: Hardware key or passkey (phishing-resistant) > Authenticator app / push with number matching (can be phished) > SMS (last resort)

## Banking Security

- Transaction alerts on ALL accounts
- Positive pay / ACH filters if bank offers
- Dual authorization for wires
- Dedicated banking device if practical
- Individual credit cards per employee with limits
- Review connected bank feeds in accounting software

## Payroll Protection

- MFA on payroll system
- Dual authorization for routing number changes
- Phone verification for direct deposit changes
- Separation of duties (entry vs approval)

## Recovery Planning

- Recovery codes generated, printed, stored in physical safe
- Password manager recovery configured (Bitwarden emergency access on paid plans; 1Password Emergency Kit and a second person who can recover accounts)
- Succession plan for digital accounts documented

## Breach Response

1. Change password from DIFFERENT device
2. Check for forwarding rules / unauthorized changes
3. Sign out all sessions
4. Check financial accounts. If money moved, do this FIRST: call the bank fraud line, then report at ic3.gov
5. Alert team
6. Document with timestamps
