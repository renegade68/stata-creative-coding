* Merry Christmas from the home of Stata to the world. Run the whole do-file in the unzipped folder.
* By default use the route table computed in Stata. No packages or internet needed.
* To calculate it again with nwcommands, run routes.do in a fresh session first.
version 16
confirm file "lights.csv"
confirm file "ornament.tpl"
preserve
clear
import delimited using "lights.csv", clear varnames(1) case(lower)
assert _N==700
assert hop==0 if _nwnode=="IAH"
assert inrange(source0,0,699) if hop>0
assert hop[source0+1]==hop-1 if hop>0
capture mata: mata drop icn_card()
mata:
void icn_card()
{
    real scalar i,f
    real matrix a
    string scalar s,data
    string colvector airports
    f=fopen("ornament.tpl","r")
    s=fread(f,5000000)
    fclose(f)
    assert(strpos(s,"/*LIGHTS*/")>0)
    airports=st_sdata(.,"_nwnode")
    a=st_data(.,("lat","lon","hop","source0","degree"))
    a=editmissing(a,-1)
    data="["
    for(i=1;i<=rows(a);i++){
        assert(regexm(airports[i],"^[A-Z0-9]+$"))
        data=data+(i==1 ? "" : ",")+"["+char(34)+airports[i]+char(34)+","+invtokens(strtrim(strofreal(a[i,.],"%18.10g")),",")+"]"
    }
    s=subinstr(s,"/*LIGHTS*/",data+"]")
    f=fopen(st_local("stage"),"w")
    fwrite(f,s)
    fclose(f)
}
end
tempfile stage
mata: icn_card()
mata: mata drop icn_card()
restore
copy "`stage'" "Christmas.html", replace
display "Open Christmas.html in your browser. Drag the globe to rotate."
