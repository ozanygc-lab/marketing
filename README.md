# 📘 Marketing Digital AI

Plateforme SaaS pour créer, éditer et vendre des ebooks générés par intelligence artificielle.

## 🎯 Fonctionnalités

- ✅ **Authentification complète** (login, signup, forgot password)
- ✅ **Interface utilisateur moderne** avec design Lovable (gradients, backdrop-blur)
- ✅ **4 plans d'abonnement** (Starter, Basic, Pro, Business)
- ✅ **Pages principales** (landing, pricing, dashboard)
- 🚧 **Génération d'ebooks par IA** (à implémenter)
- 🚧 **Éditeur de chapitres** (à implémenter)
- 🚧 **Export PDF** (à implémenter)
- 🚧 **Pages de vente publiques** (à implémenter)
- 🚧 **Paiements Stripe** (à implémenter)

## 🛠️ Stack Technique

- **Next.js 14.2.18** (App Router)
- **React 18.2.0**
- **TypeScript 5**
- **Tailwind CSS 3.4.17**
- **Supabase** (authentification + base de données)
- **OpenAI GPT-4** (génération de contenu)
- **Stripe** (paiements)
- **Resend** (emails)

## 📋 Ce que VOUS devez faire (tâches manuelles)

### 1️⃣ Installer les dépendances

```bash
npm install
```

### 2️⃣ Configurer Supabase

1. Créez un compte sur [supabase.com](https://supabase.com)
2. Créez un nouveau projet
3. Allez dans **Settings > API** et copiez :
   - `Project URL` → `NEXT_PUBLIC_SUPABASE_URL`
   - `anon public` key → `NEXT_PUBLIC_SUPABASE_ANON_KEY`
   - `service_role` key → `SUPABASE_SERVICE_ROLE_KEY`

4. **Exécutez la migration SQL** :
   - Allez dans **SQL Editor** dans Supabase
   - Copiez le contenu de `supabase/migrations/00001_initial_schema.sql`
   - Collez-le et cliquez sur **Run**
   - Cela créera toutes les tables, les politiques RLS et les triggers

### 3️⃣ Configurer OpenAI

1. Créez un compte sur [platform.openai.com](https://platform.openai.com)
2. Allez dans **API Keys** et créez une nouvelle clé
3. Copiez la clé → `OPENAI_API_KEY`

### 4️⃣ Configurer Stripe

1. Créez un compte sur [stripe.com](https://stripe.com)
2. Allez dans **Developers > API keys** :
   - Copiez la `Publishable key` → `NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY`
   - Copiez la `Secret key` → `STRIPE_SECRET_KEY`

3. Configurez un webhook (plus tard quand vous déploierez) :
   - Allez dans **Developers > Webhooks**
   - Ajoutez une endpoint : `https://votredomaine.com/api/webhooks/stripe`
   - Sélectionnez les événements : `checkout.session.completed`
   - Copiez le `Signing secret` → `STRIPE_WEBHOOK_SECRET`

### 5️⃣ Configurer Resend (optionnel pour l'instant)

1. Créez un compte sur [resend.com](https://resend.com)
2. Allez dans **API Keys** et créez une nouvelle clé
3. Copiez la clé → `RESEND_API_KEY`
4. Configurez votre email d'envoi → `RESEND_FROM_EMAIL`

### 6️⃣ Créer votre fichier .env.local

```bash
cp .env.example .env.local
```

Ensuite, éditez `.env.local` et remplissez TOUTES les variables avec vos vraies valeurs.

### 7️⃣ Lancer le projet en développement

```bash
npm run dev
```

Ouvrez [http://localhost:3000](http://localhost:3000) dans votre navigateur.

### 8️⃣ Tester l'authentification

1. Allez sur [http://localhost:3000/signup](http://localhost:3000/signup)
2. Créez un compte
3. Vérifiez que vous êtes redirigé vers `/dashboard`
4. Vérifiez dans Supabase que :
   - Votre utilisateur existe dans **Authentication > Users**
   - Une subscription "starter" a été créée automatiquement dans la table `subscriptions`

## 📁 Structure du projet

```
marketing-digital/
├── app/                        # Pages Next.js (App Router)
│   ├── layout.tsx             # Layout racine
│   ├── page.tsx               # Landing page
│   ├── globals.css            # Styles Tailwind
│   ├── login/                 # Page de connexion
│   ├── signup/                # Page d'inscription
│   ├── forgot-password/       # Réinitialisation mot de passe
│   ├── pricing/               # Page tarifs
│   └── dashboard/             # Dashboard (protégé)
├── lib/
│   └── supabase/              # Clients Supabase
│       ├── client.ts          # Client browser
│       ├── server.ts          # Client serveur
│       └── service.ts         # Client service role
├── supabase/
│   └── migrations/            # Migrations SQL
│       └── 00001_initial_schema.sql
├── middleware.ts              # Protection des routes
└── .env.example               # Template des variables
```

## 🗄️ Base de données

Les tables créées par la migration SQL :

- **ebooks** : Les ebooks créés par les utilisateurs
- **chapters** : Les chapitres de chaque ebook
- **ebook_assets** : Les fichiers (PDFs, couvertures)
- **subscriptions** : Les abonnements des utilisateurs
- **orders** : Les commandes d'ebooks
- **usage_tracking** : Suivi de l'utilisation mensuelle

Toutes les tables ont des politiques RLS (Row Level Security) activées pour la sécurité.

## 💰 Plans d'abonnement

| Plan     | Prix  | Commission | Ebooks/mois | Modifs/ebook | PDFs/mois |
|----------|-------|------------|-------------|--------------|-----------|
| Starter  | 0€    | 15%        | 3           | 5            | 2         |
| Basic    | 10€   | 10%        | 10          | 20           | 10        |
| Pro      | 49€   | 5%         | ∞           | ∞            | ∞         |
| Business | 149€  | 0%         | ∞           | ∞            | ∞         |

## 🚀 Prochaines étapes (fonctionnalités à implémenter)

1. **API de génération d'ebooks** (`/api/ebooks/generate`)
2. **Page d'édition de chapitres** (`/dashboard/ebooks/[id]/edit`)
3. **Export PDF** (`/api/ebooks/[id]/generate-pdf`)
4. **Pages publiques** (`/e/[slug]`)
5. **Webhooks Stripe** (`/api/webhooks/stripe`)
6. **Système de limites** (vérifier usage_tracking)

## 📝 Notes importantes

- ⚠️ **Pas de Google Fonts** dans le layout pour éviter les erreurs réseau
- ⚠️ **Suspense requis** pour `useSearchParams()` dans `/login`
- ⚠️ **Types TypeScript** obligatoires pour `cookiesToSet` dans middleware et server.ts
- ⚠️ **RLS activé** sur toutes les tables pour la sécurité
- ⚠️ **Trigger automatique** pour créer une subscription "starter" à l'inscription

## 📞 Support

Si vous avez des questions, consultez la documentation des services :

- [Next.js Documentation](https://nextjs.org/docs)
- [Supabase Documentation](https://supabase.com/docs)
- [Stripe Documentation](https://stripe.com/docs)
- [OpenAI Documentation](https://platform.openai.com/docs)

## 📄 Licence

Projet personnel - Tous droits réservés
