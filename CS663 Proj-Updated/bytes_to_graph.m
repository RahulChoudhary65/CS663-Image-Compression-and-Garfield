function [Graph,stop] = bytes_to_graph(d,start)
    G ='';
    open =0;
    close =0;
    i=start;
    
    while(1)
        
        if(d(i)==1)
            if(d(i+1)==123)
                open =open+1;
                
                G=[G,'{'];
                i=i+2;
            else
                if(d(i+1)==125)
                    G =G(1:end-1);
                    G=[G,'},'];
                    i=i+2;
                    close =close+1;
                end
            end
        else %d(i)=2
            if(d(i+1)>127) % 2's complement  : -ve
                d(i+1)=d(i+1)-256;
            end
            G=[G,num2str(d(i+1))];
           
            G=[G,','];
            i=i+2;
           
        end  

        if(open==close)
            stop =i;
            G =G(1:end-1);
            break;
        end
    end
    %G =G(1:end-1);
    Graph =eval(G);
    
end
