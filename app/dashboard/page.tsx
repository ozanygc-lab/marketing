import { redirect } from 'next/navigation'
import { createClient } from '@/lib/supabase/server'
import Link from 'next/link'

export default async function DashboardPage() {
  const supabase = await createClient()

  const {
    data: { user },
  } = await supabase.auth.getUser()

  if (!user) {
    redirect('/login')
  }

  const handleSignOut = async () => {
    'use server'
    const supabase = await createClient()
    await supabase.auth.signOut()
    redirect('/login')
  }

  return (
    <div className="min-h-screen bg-gradient-to-br from-purple-50 via-blue-50 to-pink-50">
      {/* Header */}
      <header className="bg-white/80 backdrop-blur-lg border-b border-white/20">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4">
          <div className="flex items-center justify-between">
            <Link href="/dashboard" className="flex items-center">
              <h1 className="text-2xl font-bold bg-gradient-to-r from-purple-600 to-blue-600 bg-clip-text text-transparent">
                Marketing Digital AI
              </h1>
            </Link>
            <div className="flex items-center gap-4">
              <span className="text-gray-600">{user.email}</span>
              <form action={handleSignOut}>
                <button
                  type="submit"
                  className="text-gray-600 hover:text-gray-900 transition"
                >
                  Déconnexion
                </button>
              </form>
            </div>
          </div>
        </div>
      </header>

      {/* Dashboard Content */}
      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-12">
        <div className="mb-8">
          <h2 className="text-3xl font-bold text-gray-900 mb-2">
            Bienvenue sur votre tableau de bord
          </h2>
          <p className="text-gray-600">
            Gérez vos ebooks, suivez vos ventes et développez votre business
          </p>
        </div>

        {/* Stats Cards */}
        <div className="grid md:grid-cols-4 gap-6 mb-8">
          <div className="bg-white/80 backdrop-blur-lg rounded-2xl p-6 border border-white/20">
            <p className="text-gray-600 text-sm mb-1">Ebooks créés</p>
            <p className="text-3xl font-bold text-gray-900">0</p>
          </div>
          <div className="bg-white/80 backdrop-blur-lg rounded-2xl p-6 border border-white/20">
            <p className="text-gray-600 text-sm mb-1">Ventes totales</p>
            <p className="text-3xl font-bold text-gray-900">0€</p>
          </div>
          <div className="bg-white/80 backdrop-blur-lg rounded-2xl p-6 border border-white/20">
            <p className="text-gray-600 text-sm mb-1">Commandes</p>
            <p className="text-3xl font-bold text-gray-900">0</p>
          </div>
          <div className="bg-white/80 backdrop-blur-lg rounded-2xl p-6 border border-white/20">
            <p className="text-gray-600 text-sm mb-1">Plan actuel</p>
            <p className="text-xl font-bold bg-gradient-to-r from-purple-600 to-blue-600 bg-clip-text text-transparent">
              Starter
            </p>
          </div>
        </div>

        {/* Quick Actions */}
        <div className="bg-white/80 backdrop-blur-lg rounded-2xl p-8 border border-white/20 mb-8">
          <h3 className="text-xl font-bold text-gray-900 mb-4">Actions rapides</h3>
          <div className="grid md:grid-cols-3 gap-4">
            <button className="bg-gradient-to-r from-purple-600 to-blue-600 text-white px-6 py-4 rounded-lg font-semibold hover:from-purple-700 hover:to-blue-700 transition">
              + Créer un ebook
            </button>
            <Link
              href="/pricing"
              className="bg-white text-gray-900 px-6 py-4 rounded-lg font-semibold hover:bg-gray-50 transition border border-gray-200 text-center"
            >
              Améliorer mon plan
            </Link>
            <button className="bg-white text-gray-900 px-6 py-4 rounded-lg font-semibold hover:bg-gray-50 transition border border-gray-200">
              Voir mes statistiques
            </button>
          </div>
        </div>

        {/* Empty State */}
        <div className="bg-white/80 backdrop-blur-lg rounded-2xl p-12 border border-white/20 text-center">
          <div className="w-16 h-16 bg-gradient-to-r from-purple-600 to-blue-600 rounded-full flex items-center justify-center mx-auto mb-4">
            <svg className="w-8 h-8 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.747 0 3.332.477 4.5 1.253v13C19.832 18.477 18.247 18 16.5 18c-1.746 0-3.332.477-4.5 1.253" />
            </svg>
          </div>
          <h3 className="text-2xl font-bold text-gray-900 mb-2">
            Vous n&apos;avez pas encore d&apos;ebooks
          </h3>
          <p className="text-gray-600 mb-6">
            Commencez par créer votre premier ebook avec l&apos;IA
          </p>
          <button className="bg-gradient-to-r from-purple-600 to-blue-600 text-white px-8 py-3 rounded-lg font-semibold hover:from-purple-700 hover:to-blue-700 transition">
            Créer mon premier ebook
          </button>
        </div>
      </main>
    </div>
  )
}
