# Test report of mwlwifi 10.5.0.0 (release candidate)

Each check is made on the air, with a real client, on a router in service.

| | Pass | Fail | Do not apply |
|---|---|---|---|
| WRT3200ACM, 2.4 GHz | 75 | 5 | 5 |
| WRT3200ACM, 5 GHz | 58 | 6 | 7 |
| WRT1900AC v1, 5 GHz | 41 | 4 | 25 |

- WRT3200ACM: 28 December, firmware 9.3.240.14, OpenWrt 25.12.6. The driver has been rebased on `master` since. At 5 GHz, 19 checks were made in a second run: in the first one the client of the bench could no longer join, from some point on.
- WRT1900AC v1: 30 December, a bench build of the firmware just before 7.2.240.95. The 2.4 GHz radio has not been through the series.

## What fails

- **transmit power**, everywhere: the setting changes nothing;
- **WPA and WPA2 together with TKIP and CCMP**, 88W8964: nobody can join, as in `master`;
- **`iw set bitrates`**, 88W8964: refused;
- **WPA2-Enterprise asked again every 8 s**, 88W8964 at 2.4 GHz: the client left once;
- **five classes of traffic**, 88W8864: one of the five gets 75 Mbit/s, the others 324 and more;
- **HT40- and the channel switch**, 5 GHz: the client of the bench has to stay on channel 36, so this says nothing of the router.

## What does not apply

This is mostly what the 88W8864 does not have (CCMP-256, GCMP, BIP-GMAC, BIP-CMAC-256), what hostapd or wpa_supplicant of the bench was built without (OWE, WEP), and the RTS threshold, which cfg80211 forgets before Linux 6.18.67.

## All the checks

Empty: not a check of that band. "client": the router is the client.

| Check | WRT3200ACM, 2.4 GHz | WRT3200ACM, 5 GHz | WRT1900AC v1, 5 GHz |
|---|---|---|---|
| cipher none | pass | pass | pass |
| cipher TKIP, WPA | pass | pass | pass |
| cipher TKIP, WPA2 | pass | pass | pass |
| cipher WPA and WPA2 mixed | **fail** | **fail** | pass |
| cipher WPA and WPA2 mixed, joined with WPA | **fail** | **fail** | pass |
| cipher CCMP with a TKIP group key | pass | pass | pass |
| cipher CCMP | pass | pass | pass |
| cipher CCMP-256 | pass | pass | n/a |
| cipher GCMP | pass | pass | n/a |
| cipher GCMP-256 | pass | pass | n/a |
| 802.11w AES-128-CMAC | pass | pass | pass |
| 802.11w BIP-GMAC-128 | pass | pass | n/a |
| 802.11w BIP-GMAC-256 | pass | pass | n/a |
| 802.11w BIP-CMAC-256 | pass | pass | n/a |
| cipher WPA3 SAE, CCMP | pass | pass | pass |
| cipher WPA3 SAE, GCMP-256 | pass | pass | n/a |
| cipher OWE | n/a | n/a | n/a |
| cipher WEP104 | n/a | n/a | n/a |
| client, none | pass | pass | pass |
| client, TKIP, WPA | pass | pass | pass |
| client, TKIP, WPA2 | pass | pass | pass |
| client, WPA and WPA2 mixed | pass | pass | pass |
| client, WPA and WPA2 mixed, joined with WPA | pass | pass | pass |
| client, CCMP with a TKIP group key | pass | pass | pass |
| client, CCMP | pass | pass | pass |
| client, CCMP-256 | pass | pass | n/a |
| client, GCMP | pass | pass | n/a |
| client, GCMP-256 | pass | pass | n/a |
| client, 802.11w AES-128-CMAC | pass | pass | pass |
| client, 802.11w BIP-GMAC-128 | pass | pass | n/a |
| client, 802.11w BIP-GMAC-256 | pass | pass | n/a |
| client, 802.11w BIP-CMAC-256 | pass | pass | n/a |
| client, WPA3 SAE, CCMP | pass | pass | pass |
| client, WPA3 SAE, GCMP-256 | pass | pass | n/a |
| client, OWE | n/a | n/a | n/a |
| client, WEP104 | n/a | n/a | n/a |
| mesh, SAE | pass | pass |  |
| group key renewed | pass | pass | pass |
| client, group key renewed | pass | pass | pass |
| pairwise key renewed | pass | pass | pass |
| client, pairwise key renewed | pass | pass | pass |
| keys heard from outside, both renewed | pass | pass | n/a |
| keys heard from outside, client sent away | pass | pass | n/a |
| packet numbers, GCMP | pass | pass | n/a |
| packet numbers, GCMP-256 | pass | pass | n/a |
| setting RTS threshold | n/a | n/a | n/a |
| setting transmit power | **fail** | **fail** | **fail** |
| setting hidden name | pass | pass | pass |
| beacon changed while the BSS runs | pass | pass | pass |
| rates chosen by the host | **fail** | **fail** | pass |
| WPA2-Enterprise, asked again every 8 s | **fail** | pass | pass |
| five classes of traffic in a row | pass | pass | **fail** |
| survey | pass | pass | pass |
| scan | pass | pass | pass |
| monitor | pass | pass | pass |
| power save of a client | pass | pass | pass |
| U-APSD of a client | pass | n/a | n/a |
| PS-Poll of a client | pass | n/a | n/a |
| radio 802.11b only | pass |  |  |
| radio 802.11b and g | pass |  |  |
| radio 802.11g only | pass |  |  |
| radio HT20, long guard interval | pass |  |  |
| radio HT20, channel 1 | pass |  |  |
| radio HT20, channel 2 | pass |  |  |
| radio HT20, channel 3 | pass |  |  |
| radio HT20, channel 4 | pass |  |  |
| radio HT20, channel 5 | pass |  |  |
| radio HT20, channel 6 | pass |  |  |
| radio HT20, channel 7 | pass |  |  |
| radio HT20, channel 8 | pass |  |  |
| radio HT20, channel 9 | pass |  |  |
| radio HT20, channel 10 | pass |  |  |
| radio HT20, channel 11 | pass |  |  |
| radio HT20, channel 12 | pass |  |  |
| radio HT20, channel 13 | pass |  |  |
| radio HT40+, channel 1 | pass |  |  |
| radio HT40+, channel 9 | pass |  |  |
| radio HT40-, channel 5 | pass |  |  |
| radio HT40-, channel 13 | pass |  |  |
| radio channel switch announced to the client | pass | **fail** | **fail** |
| radio EDCA parameters | pass | pass | pass |
| radio antennas | pass | pass | pass |
| radio 16 BSS | pass | pass | pass |
| slot of another BSS | pass | pass | pass |
| radio beacon interval | pass | pass | pass |
| radio 802.11a only |  | pass | pass |
| radio HT20 |  | pass | pass |
| radio HT40+ |  | pass | pass |
| radio HT40-, channel 40 |  | **fail** | **fail** |
| radio VHT20 |  | pass | pass |
| radio VHT40 |  | pass | pass |
| radio VHT80 |  | pass | pass |
