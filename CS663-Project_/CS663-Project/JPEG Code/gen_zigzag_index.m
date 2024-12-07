function z = gen_zigzag_index(m,n)
    z = [];
    i=1;j=1;
    while(i~=m+1 && j~=n+1)
        %fprintf("(%d,%d)\n",i,j);
        z = [z, i+(j-1)*n];
        if(i==1 || i==8)  % first and last rows : move horizontal
            if(mod(j,2)==1)
                j=j+1;
            else  
                if(i==1)        % down diag                   %DD : i=1 & j is even
                    j = j-1;                                  %   : j=8 & i is odd    
                    i = i+1;                                  %   : j!=1,8, j%2 !=i%2  
                else
                     j=j+1;                                   %DU : i=8 j is even  
                     i = i-1; % up daig                       %   : j=1 i is odd                                   
                end                                           %   : j!=1,8, j%2 ==i%2                    
            end                                               %MR :  i=1 or 8, j is odd  
        else                                                  %MD :  j=1 or 8, i is even          
            if(j==1 || j==8)
                if(mod(i,2)==0)
                    i=i+1; %move down
                else
                    if(j==1)
                        i=i-1;
                        j=j+1; %diag up
                    else
                         i=i+1;
                         j =j-1; % diag down
                    end
                end
            else 
                if(mod(i,2)==mod(j,2))
                    i=i-1;
                    j=j+1; % diag up

                else
                    i=i+1;
                    j=j-1; % diag down
                end

            end
        end
    end
end
