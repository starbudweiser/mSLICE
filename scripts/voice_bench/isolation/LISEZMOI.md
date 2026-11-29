# Qualité de l'isolation de la voix : essais du 29/11/2026

Banc : phrases synthétiques (`say`, voix françaises) mélangées à de la musique (ambiante, rock dense, électro) au même niveau que la voix ; sorties alignées sur la référence propre,
SI-SDR et distorsion spectrale (écart log-spectral moyen, en dB) sur les trames de parole. `metrics.py` ; les sorties viennent de `mSLICE --iso-run` (macOS seul) et `--dfn-run` (DeepFilterNet3).

| Variante | distorsion (ambiante / rock / électro) | SI-SDR (ambiante / rock / électro) |
| --- | --- | --- |
| macOS seul | 16,0 / 17,3 / 17,1 dB | 8,0 / 7,6 / 8,5 dB |
| macOS puis DeepFilterNet (ancien réglage) | 11,5 / 13,9 / 13,5 dB | 7,9 / 7,4 / 7,8 dB |
| DeepFilterNet seul (nouveau défaut « Naturelle ») | 9,5 / 12,2 / 9,8 dB | 8,0 / 6,9 / 6,0 dB |

Limite : voix de synthèse, sans réverbération ni bruitages de film. DeepFilterNet seul retire un peu moins de musique très forte (SI-SDR plus bas sur l'électro) : d'où le choix « Renforcée » dans les Réglages.
