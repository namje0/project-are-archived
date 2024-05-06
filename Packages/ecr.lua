local REQUIRED_MODULE = require(script.Parent._Index["centau_ecr@0.8.0"]["ecr"])
export type entity = REQUIRED_MODULE.entity 
export type Signal<T...> = REQUIRED_MODULE.Signal<T...>
export type Connection = REQUIRED_MODULE.Connection 
export type Handle = REQUIRED_MODULE.Handle 
export type View<T...> = REQUIRED_MODULE.View<T...>
export type Observer<T...> = REQUIRED_MODULE.Observer<T...>
export type Group<T...> = REQUIRED_MODULE.Group<T...>
export type Registry = REQUIRED_MODULE.Registry 
export type Queue<T...> = REQUIRED_MODULE.Queue<T...>
return REQUIRED_MODULE
