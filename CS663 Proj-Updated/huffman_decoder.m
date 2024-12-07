function symb= huffman_decoder(G,code)
        if(strlength(code)==1)
            if(code=='0')
                try
                symb =G{1};
                catch e
                    disp(code);
                    disp(G);
                end
            else
                try
                symb =G{2};
                catch e
                    disp(code)
                    disp(G)
                end
            end
        else   
            if(code(1)=='0')
                try 
               
                symb=huffman_decoder(G{1},code(2:end));
                catch e
                    disp(code);
                    disp(G)
                end
            else
                try 
                symb=huffman_decoder(G{2},code(2:end));
                catch e
                    disp(code)
                    disp(G);
                end

            end
        end
end