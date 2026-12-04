import { invoke } from "@tauri-apps/api/core";

let cached: Promise<boolean> | null = null;

// True si la app se instaló desde Microsoft Store. Se consulta una sola vez.
export function isStoreBuild(): Promise<boolean> {
  if (!cached) {
    cached = invoke<boolean>("is_store_build").catch(() => false);
  }
  return cached;
}
