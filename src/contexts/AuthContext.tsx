// src/contexts/AuthContext.tsx

import React, { createContext, useContext, useState, ReactNode } from 'react';
import { Usuario } from '../types';

interface AuthContextType {
  usuario: Usuario | null;
  token: string | null;
  login: (usuario: Usuario, token: string) => void;
  logout: () => void;
}

const AuthContext = createContext<AuthContextType | undefined>(undefined);

const STORAGE_KEY = 'agenda_escolar_sessao';

// Lê a sessão salva, descartando-a se o token (JWT) já expirou.
function carregarSessao(): { usuario: Usuario; token: string } | null {
  try {
    const salvo = localStorage.getItem(STORAGE_KEY);
    if (!salvo) return null;
    const sessao = JSON.parse(salvo);
    const payload = JSON.parse(atob(sessao.token.split('.')[1].replace(/-/g, '+').replace(/_/g, '/')));
    if (payload.exp && payload.exp * 1000 < Date.now()) {
      localStorage.removeItem(STORAGE_KEY);
      return null;
    }
    return sessao;
  } catch {
    localStorage.removeItem(STORAGE_KEY);
    return null;
  }
}

export function AuthProvider({ children }: { children: ReactNode }) {
  const [sessaoInicial] = useState(carregarSessao);
  const [usuario, setUsuario] = useState<Usuario | null>(sessaoInicial?.usuario ?? null);
  const [token, setToken] = useState<string | null>(sessaoInicial?.token ?? null);

  // Recebe os dados do Login.tsx, guarda no estado e mantém a sessão ao recarregar a página
  const login = (usuario: Usuario, token: string) => {
    setUsuario(usuario);
    setToken(token);
    localStorage.setItem(STORAGE_KEY, JSON.stringify({ usuario, token }));
  };

  const logout = () => {
    setUsuario(null);
    setToken(null);
    localStorage.removeItem(STORAGE_KEY);
  };

  return (
    <AuthContext.Provider value={{ usuario, token, login, logout }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const context = useContext(AuthContext);
  if (context === undefined) {
    throw new Error('useAuth deve ser usado dentro de AuthProvider');
  }
  return context;
}
