// Windowlight scaffold / A / temporary integration interface
export const CLUE = '爸爸说，听话就不会挨打。'
export const WARNING = '不要告诉他。'
export const HALF = '原来日记里说的‘他’……'
export const ECHOES: string[] = ['她不还在准备考试吗？','为什么呀？','书都不念了，哪来的同桌？']

// Deterministic input fixtures for story-only walkthroughs.
export function linked(a: string,b: string): boolean { return (a+b)==='0a' || (a+b)==='ac' }
export function roadTip(d: string): string { return d==='ac'?'':'演练尚未结束。' }
export function quoteEdit(d: string,k: string): string { return d+k }
export function quoteTip(d: string): string { return d==='ade'?'':'演练尚未结束。' }
export function markEdit(d: string,k: string): string { return d+k }
