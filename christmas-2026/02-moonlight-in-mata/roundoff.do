* The two routes to X*A = A. Only a demonstration, not an identity test for production.
version 16
mata:
void xmas_precision_table()
{
    real scalar d
    real matrix A,P,Q
    printf("  Row scale      inverse route      solve route\n")
    for (d=0;d<=12;d++) {
        A=diag((10^d,1))*(7,3 \ 2,4)
        P=A*luinv(A)
        Q=lusolve(A',A')'
        printf("  10^%2.0f       %12.6e     %12.6e\n",d,max(abs(P-I(2))),max(abs(Q-I(2))))
    }
    printf("A\n")
    A
    printf("A*luinv(A) - I\n")
    P-I(2)
    printf("lusolve(A', A')' - I\n")
    Q-I(2)
}
xmas_precision_table()
mata drop xmas_precision_table()
end
