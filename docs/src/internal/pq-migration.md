# PQ migration

The key words "MUST", "MUST NOT", "REQUIRED", "SHALL", "SHALL
NOT", "SHOULD", "SHOULD NOT", "RECOMMENDED", "NOT RECOMMENDED",
"MAY", and "OPTIONAL" in this document are to be interpreted as
described in BCP 14 [RFC2119] [RFC8174] when, and only when, they
appear in all capitals, as shown here.

machine keys SHALL be placed in a suitable subdirectory described
below under the following hierarchy: `/a-k/xw.p`. the directory
SHALL have permissions of `0o500`, while that of the key SHALL be
`0o400`.

for non-impermanent systems, the suitable directory SHALL be located
under `/var/lib/private/`.

for impermanent systems, the suitable directory for the physical file
SHALL be `/persist/private`.
