import { LogOut } from 'lucide-react'
import { supabase } from '../lib/supabaseClient'
import { useAuth } from '../context/AuthContext'

export default function FridgePage() {
  const { user } = useAuth()

  return (
    <div className="p-6">
      <h1 className="text-2xl font-bold text-green-700">Мой холодильник</h1>
      <p className="mt-2 text-gray-600">Вы вошли как {user.email}</p>
      <button
        onClick={() => supabase.auth.signOut()}
        className="mt-4 flex items-center gap-2 rounded-lg bg-gray-100 px-4 py-2"
      >
        <LogOut size={18} /> Выйти
      </button>
    </div>
  )
}