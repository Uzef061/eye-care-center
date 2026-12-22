/**
 * Manager authentication is delegated exclusively to Supabase Auth.
 * No local/demo credential path is permitted for the manager portal.
 */
import { supabase } from '../lib/supabase';

export const loginAdmin = async (emailOrId, password) => {
  const identifier = typeof emailOrId === 'string' ? emailOrId.trim() : '';
  if (!identifier || typeof password !== 'string' || !password) {
    return { success: false, message: 'Please enter both Manager Email/ID and Password.' };
  }

  if (!supabase) {
    return {
      success: false,
      message: 'Manager sign-in is unavailable because Supabase is not configured. Please contact the site administrator.'
    };
  }

  const email = identifier.includes('@') ? identifier : `${identifier}@visionx.com`;

  try {
    const { data, error } = await supabase.auth.signInWithPassword({ email, password });
    if (error || !data?.session || !data?.user) {
      return {
        success: false,
        message: 'Invalid Manager credentials. Please check your Email/ID and Password.'
      };
    }
    return { success: true, user: data.user, session: data.session };
  } catch {
    return {
      success: false,
      message: 'Manager sign-in could not be completed. Please try again later.'
    };
  }
};

export const isAuthenticatedAdmin = async () => {
  if (!supabase) return false;
  try {
    const { data, error } = await supabase.auth.getSession();
    return !error && Boolean(data?.session?.user);
  } catch {
    return false;
  }
};

export const logoutAdmin = async () => {
  if (supabase) {
    try {
      await supabase.auth.signOut();
    } catch {
      // The local Supabase session is cleared by signOut when available.
    }
  }
};
