# Ressources IA du parc — règle et registre

> **Décision du 21/12/2026** — suite à la cartographie complète des intégrations IA
> du parc : **statu quo assumé**, deux moteurs Ollama coexistent avec des rôles
> distincts (vision vs généraliste). Ce document acte la règle et fait office de
> registre officiel.
>
> Note de publication : conformément au pare-feu open source (oss-guard), ce document
> ne nomme pas les apps internes hors `doc-ia` — elles y sont désignées par leur rôle
> (l'app GED, la console IA du parc…).

## La règle

**Aucune app n'embarque sa propre IA.** Une app qui a besoin d'IA appelle le service
partagé du parc via M2M (découverte Hub + `depends.yaml`). Toute nouvelle intégration
IA (client LLM, moteur embarqué, clé d'API dédiée) hors des services listés ci-dessous
est une violation de la règle et doit faire l'objet d'une décision d'architecture
explicite.

Modèle à suivre : la bascule du 30/11/2026 où l'app GED a remplacé son Ollama
embarqué par le service doc-ia en M2M (découverte Hub, `depends.yaml`, polling) —
plus aucune trace d'inférence dans son dépôt depuis (plan détaillé dans le dépôt de
l'app GED : `docs/superpowers/plans/2026-11-30-ged-docia-bascule.md`).

## Le registre (qui fait quoi)

| Ressource | Service/app | Modèle | Statut | Consommateurs |
|---|---|---|---|---|
| Intelligence documentaire (classification + extraction de champs) | `doc-ia` | **Qwen2.5-VL-7B-Instruct** (vision, GGUF Q4_K_M + projector mmproj ; tag Ollama `docia-llm`) | Service partagé `IS_SHARED=true`, contrat M2M ouvert (`APPS/doc-ia/backend/m2m_share.yaml`) | l'app GED (client natif), la console IA (outils agent `doc_ia__*`) |
| LLM généraliste (chat, agent outillé inter-apps) | la console IA du parc | `qwen3:8b` (GPU ≥ 10 Go VRAM) / `lfm25-thinking` (repli CPU) | Moteur interne à la console — non exposé M2M (statu quo assumé) | la console uniquement |
| Dictée vocale serveur | la console IA du parc | faster-whisper (PCM 16 kHz, hors event loop) | Interne console | la console |
| OCR navigateur | deux apps métier (lecture PDF, scan de codes série) | tesseract.js (WASM + tessdata embarqués, hors-ligne) | Accepté : zéro réseau, zéro clé | — |

### Contrat M2M de doc-ia (5 endpoints)

`POST /api/v1/analyses` (multipart, 202 async) · `GET /api/v1/analyses/{id}` ·
`GET /api/v1/models` (santé `{active, installed, ollama_ok}`) · `POST .../reprocess` ·
`POST .../cancel` — détaillé dans `APPS/doc-ia/docs/API.md`.

## Nommage

Le modèle de doc-ia s'appelle **Qwen2.5-VL** (vision). `docia-llm` n'est que le tag
Ollama construit depuis `APPS/doc-ia/docker/Modelfile` : dans la documentation et les
interfaces, citer le nom du modèle, pas le tag seul.

## OCR tesseract (note)

Quatre copies coexistent (doc-ia et l'app GED côté serveur, deux apps métier côté
navigateur). Dédoublonnage non prioritaire : les copies front sont hors-ligne et
sans dépendance réseau. Une mutualisation serveur passerait par doc-ia le jour où
l'extraction OCR devient un besoin partagé.

## Option non retenue le 21/12/2026 (à réévaluer)

La convergence vers un moteur Ollama unique — piloté par la console IA (gestion du
cycle de vie déjà en place sur ses routes `/api/llm/models`), doc-ia en consommateur —
reste documentée : gain RAM/VRAM, gestion des modèles centralisée, suppression du
second client Python Ollama. Réévaluer si le coût mémoire des deux moteurs devient
contraignant ou si une troisième app a besoin d'un LLM généraliste.
