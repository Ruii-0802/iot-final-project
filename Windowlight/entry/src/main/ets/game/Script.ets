// Windowlight scaffold / B / temporary integration interface
import { Run,S } from './Story'
export class Line {
  who: number = 0
  text: string = ''
}
export class Mark {
  title: string = ''
  body: string = ''
  art: string = 'diary'
}
export function messages(r:Run,page:S): Line[]{return []}
export function logPages(r:Run,pending:boolean=false): S[]{return []}
export function notes(r:Run,pending:boolean=false): Mark[]{return []}
export function hint(r:Run):string{return '当前为框架演练。可通过右上角暂停，回到书封。'}
export function solution(r:Run):string{return ''}
