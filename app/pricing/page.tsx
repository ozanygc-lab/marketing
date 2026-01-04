import Link from 'next/link'

const plans = [
  {
    name: 'Starter',
    price: '0€',
    priceDetail: 'Gratuit pour toujours',
    commission: '15%',
    features: [
      '3 ebooks par mois',
      '5 modifications par ebook',
      '2 exports PDF par mois',
      'Pages de vente publiques',
      'Support par email',
    ],
    cta: 'Commencer gratuitement',
    highlighted: false,
  },
  {
    name: 'Basic',
    price: '10€',
    priceDetail: 'par mois',
    commission: '10%',
    features: [
      '10 ebooks par mois',
      '20 modifications par ebook',
      '10 exports PDF par mois',
      'Pages de vente publiques',
      'Support prioritaire',
      'Statistiques de vente',
    ],
    cta: 'Commencer',
    highlighted: false,
  },
  {
    name: 'Pro',
    price: '49€',
    priceDetail: 'par mois',
    commission: '5%',
    features: [
      'Ebooks illimités',
      'Modifications illimitées',
      'Exports PDF illimités',
      'Pages de vente personnalisées',
      'Support prioritaire 24/7',
      'Statistiques avancées',
      'API access',
    ],
    cta: 'Commencer',
    highlighted: true,
  },
  {
    name: 'Business',
    price: '149€',
    priceDetail: 'par mois',
    commission: '0%',
    features: [
      'Tout du plan Pro',
      '0% de commission',
      'Domaine personnalisé',
      'White-label complet',
      'Account manager dédié',
      'Formation personnalisée',
      'SLA garanti',
    ],
    cta: 'Nous contacter',
    highlighted: false,
  },
]

export default function PricingPage() {
  return (
    <div className="min-h-screen bg-gradient-to-br from-purple-50 via-blue-50 to-pink-50">
      {/* Header */}
      <header className="bg-white/80 backdrop-blur-lg border-b border-white/20">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4">
          <div className="flex items-center justify-between">
            <Link href="/" className="flex items-center">
              <h1 className="text-2xl font-bold bg-gradient-to-r from-purple-600 to-blue-600 bg-clip-text text-transparent">
                Marketing Digital AI
              </h1>
            </Link>
            <nav className="flex items-center gap-4">
              <Link
                href="/login"
                className="text-gray-600 hover:text-gray-900 transition"
              >
                Connexion
              </Link>
              <Link
                href="/signup"
                className="bg-gradient-to-r from-purple-600 to-blue-600 text-white px-6 py-2 rounded-lg font-semibold hover:from-purple-700 hover:to-blue-700 transition"
              >
                Commencer
              </Link>
            </nav>
          </div>
        </div>
      </header>

      {/* Pricing Section */}
      <section className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-20">
        <div className="text-center mb-12">
          <h2 className="text-4xl md:text-5xl font-bold text-gray-900 mb-4">
            Choisissez votre plan
          </h2>
          <p className="text-xl text-gray-600">
            Commencez gratuitement, évoluez à votre rythme
          </p>
        </div>

        <div className="grid md:grid-cols-4 gap-8">
          {plans.map((plan) => (
            <div
              key={plan.name}
              className={`bg-white/80 backdrop-blur-lg rounded-2xl p-8 border ${
                plan.highlighted
                  ? 'border-purple-500 ring-2 ring-purple-500'
                  : 'border-white/20'
              } relative`}
            >
              {plan.highlighted && (
                <div className="absolute -top-4 left-1/2 -translate-x-1/2 bg-gradient-to-r from-purple-600 to-blue-600 text-white px-4 py-1 rounded-full text-sm font-semibold">
                  Plus populaire
                </div>
              )}

              <div className="mb-6">
                <h3 className="text-2xl font-bold text-gray-900 mb-2">{plan.name}</h3>
                <div className="flex items-baseline gap-1 mb-1">
                  <span className="text-4xl font-bold text-gray-900">{plan.price}</span>
                  <span className="text-gray-600">{plan.priceDetail}</span>
                </div>
                <p className="text-sm text-gray-600">Commission: {plan.commission}</p>
              </div>

              <ul className="space-y-3 mb-8">
                {plan.features.map((feature) => (
                  <li key={feature} className="flex items-start gap-2">
                    <svg
                      className="w-5 h-5 text-green-500 flex-shrink-0 mt-0.5"
                      fill="none"
                      stroke="currentColor"
                      viewBox="0 0 24 24"
                    >
                      <path
                        strokeLinecap="round"
                        strokeLinejoin="round"
                        strokeWidth={2}
                        d="M5 13l4 4L19 7"
                      />
                    </svg>
                    <span className="text-gray-600">{feature}</span>
                  </li>
                ))}
              </ul>

              <Link
                href="/signup"
                className={`block w-full text-center py-3 rounded-lg font-semibold transition ${
                  plan.highlighted
                    ? 'bg-gradient-to-r from-purple-600 to-blue-600 text-white hover:from-purple-700 hover:to-blue-700'
                    : 'bg-white text-gray-900 border border-gray-200 hover:bg-gray-50'
                }`}
              >
                {plan.cta}
              </Link>
            </div>
          ))}
        </div>

        <div className="mt-12 text-center text-gray-600">
          <p className="mb-2">Toutes les formules incluent :</p>
          <p>✓ Génération par IA (GPT-4) · ✓ Export PDF · ✓ Pages de vente · ✓ Paiements Stripe</p>
        </div>
      </section>
    </div>
  )
}
