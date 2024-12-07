function rle = run_length_encoder(x)
    rle =[];
    nz=0;
    for i=1:length(x)
        if(x(i)==0)
            nz=nz+1;
        else
            while(nz>15) % instert 15,0,0 % here 15,0
                rle =[rle;[15,0]];
                nz =nz-15;
            end

                code =[nz,x(i)];
                rle =[rle;code];
            
            


            nz=0;
        end
    end
    % inserting EOF
    if(nz)
        rle=[rle;[0,0]];
    end

    %  in case there are more than 15 zeros in between 2 non-zero AC coefficients, 
    % a special triple is inserted. That triple is (15,0,0).
end

