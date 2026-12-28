// Windowlight scaffold / C / temporary integration interface
import { Run } from './Story'
export class Library {
  volume:number = 0
  music:boolean = false
  effects:boolean = false
  instant:boolean = true
  calm:boolean = true
}
// The web host can start with the same interface. It must not persist scaffold data.
export class Loaded {
  book:Library = new Library()
  tip:string = ''
}
export class Journal {
  load():Loaded { return new Loaded() }
  store(book:Library):void {}
}
