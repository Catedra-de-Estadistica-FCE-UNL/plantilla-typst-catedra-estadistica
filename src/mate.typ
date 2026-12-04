// Notación estadística. Usar dentro de $...$ con #, o directamente por nombre en modo matemático.
#import "config.typ": num

#let media(x) = $macron(#x)$
#let esp(x) = $EE[#x]$
#let var(x) = $"Var"(#x)$
#let ecm(x) = $"ECM"(#x)$
#let sesgo(x) = $"sesgo"(#x)$
#let iid = $limits(tilde.op)^"i.i.d."$

#let Pos = math.op("Pos")
#let Me = math.upright("Me")
#let Mo = math.upright("Mo")
#let RIC = math.upright("RIC")
#let CV = math.upright("CV")

#let dBernoulli(p) = $"Bernoulli"(#p)$
#let dBin(n, p) = $"Bin"(#n, #p)$
#let dPoisson(x) = $"Poisson"(#x)$
#let dExp(x) = $"Exp"(#x)$
#let dGamma(x) = $"Gamma"(#x)$
#let dNormal(m, s) = $N(#m, #s)$
#let dF(x) = $"F"(#x)$

// Monto: precio(28050) -> "$ 28.050"
#let precio(val, dec: none) = [\$#sym.space.thin#num(val, dec: dec)]
