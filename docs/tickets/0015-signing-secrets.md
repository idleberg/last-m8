# 0015: Signing secrets

**What to build:** The GitHub setup that signing releases needs, done by hand. It reuses the Developer ID certificate and the App Store Connect API key created for Rinse M8; both belong to the Apple team, not to one app. GitHub can't copy secrets between repositories, so the values are entered again.

1. In Keychain Access → login → My Certificates, export the Developer ID Application certificate together with its key as `DeveloperID.p12` and set a password. Then encode it:

   ```sh
   openssl base64 -A -in DeveloperID.p12 -out cert-base64.txt
   ```

2. Add the repository secrets:

   ```sh
   gh secret set APPLE_CERTIFICATE < cert-base64.txt
   gh secret set APPLE_CERTIFICATE_PASSWORD          # the .p12 password
   gh secret set APPLE_SIGNING_IDENTITY              # "Developer ID Application: <Name> (<TEAMID>)"
   gh secret set APPLE_API_ISSUER                    # Issuer ID
   gh secret set APPLE_API_KEY                       # Key ID
   gh secret set APPLE_API_PRIVATE_KEY < AuthKey_<KEYID>.p8
   ```

3. Delete `DeveloperID.p12` and `cert-base64.txt`.

**Blocked by:** None (can start immediately)

**Status:** done

- [x] `gh secret list` shows the six `APPLE_*` secrets
- [x] The exported `.p12` and its base64 file are deleted
