* Run in a fresh Stata session from the 03-christmas-globe folder. Replaces lights.csv.
version 16
capture confirm file "airlines.nwdta"
if _rc {
    nwwebuse airlines, nwclear
}
else {
    nwuse "airlines", nwclear
}
nwtomata airlines, mat(xmas_links)
* Find minimum hops from Incheon. Within a hop, prefer a strong link.
mata:
void postcard(real matrix W)
{
    real colvector dist,parent,idx,score
    real scalar i,j,n,src,level
    n=rows(W)
    src=selectindex(st_sdata(.,"_nwnode"):=="ICN")[1]
    W=rowmax((vec(W),vec(W')))
    W=rowshape(W,n)
    dist=J(n,1,.)
    parent=J(n,1,.)
    dist[src]=0
    level=0
    while (anyof(dist,level)) {
        for (i=1;i<=n;i++) {
            if (dist[i]!=.) continue
            score=W[.,i]:*(dist:==level)
            if(max(score)<=0) continue
            j=selectindex(score:==max(score))[1]
            parent[i]=j-1
            dist[i]=level+1
        }
        level++
    }
    st_store(.,st_addvar("double","hop"),dist)
    st_store(.,st_addvar("double","source0"),parent)
    st_store(.,st_addvar("double","degree"),rowsum(W:>0))
}
postcard(xmas_links)
end
tab hop,missing
export delimited _nwnode Lat Lon hop source0 degree using "lights.csv", replace
