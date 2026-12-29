import { S } from './Story'
export const FX: string[] = ['page','wire','fault','chime','ring','note','drop','shutter','quiet','latch','whistle','metal','whisper','water','message']
export const GAIN: number[] = [.13,.20,.17,.19,.18,.2,.17,.19,.16,.26,.15,.32,.94,.20,.19]
export function musicGain(name: string): number {
  if (name === 'rain') return .40
  if (name === 'window') return .51
  if (name === 'bank') return .32
  if (name === 'crown') return .29
  return .38
}
export function scoreFor(p: S, home: boolean, music: boolean, fx: boolean): string {
  if (home) return music ? 'dusk' : ''
  if (p <= S.Diary || p === S.Whistle || p === S.Key ||
    p === S.Silence || p === S.Wait || p === S.Sprint) return fx ? 'rain' : ''
  if (!music) return ''
  if (p <= S.Reader) return 'dusk'
  if (p < S.At) return 'window'
  if (p <= S.Dispatch || p === S.LockedEnd) return 'bank'
  return 'crown'
}
