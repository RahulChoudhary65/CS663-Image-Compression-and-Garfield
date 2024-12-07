function [Htable, Hgraph] = huffman_encoder(x)
    global symbols;
    global codes;
    % Finding the probabilty of each symbol
    %x = nonzeros(x);  % remove zeros
    uq_x =unique(x);
    pr_uq_x =zeros(size(uq_x));
    for i=1:numel(uq_x)
        pr_uq_x(i)=sum(x==uq_x(i))/numel(x);
    end

    % Symbols : uq_x, Probability : pr_uq_x
    d =length(uq_x) -1; % depth of tree

    % Form a dict-using uq_x and prob

    D =[pr_uq_x, uq_x];
    D = num2cell(D);
    for i=1:d
        %disp probabilty for each node
        D = sortrows(D,1);
        % Form a node with the two symbols. Record the bit assignment
        node_symb = {D{2,2},D{1,2}};
        node_prob = D{1,1}+D{2,1};
        %node_code = {D{2,3},D{1,3}};
        D = D(2:end,:);
        D(1,:) = {node_prob,node_symb};
    end
    Hgraph =D{2};
    % Get code for each element of D{2}
   

    symbols=[];
    codes={};
    print_nodes(D{2},'');
    Htable = table(symbols', codes', 'VariableNames', {'Symbol', 'Code'});
         
end

%[T,G] = huffman_encoder1([3,2,2,4,3,6,6]);

%code = huffmanTable.Code{huffmanTable.Symbol == searchSymbol};
% Define symbols (as integers) and their Huffman codes
%symbols = [1, 2, 3, 4]; % Example integer symbols
%codes = {'00', '01', '10', '11'}; % Corresponding Huffman codes
%huffmanTable = table(symbols', codes', 'VariableNames', {'Symbol', 'Code'});

function  print_nodes(P,LR)
global symbols;
global codes;
    if(~iscell(P))
        %fprintf("SYMBOL=%d, Code=%s \n",P,LR);
        %symbols_l(end+1)=P;
        %codes_l(end+1)=LR;
        symbols(end+1) =P;
        codes{end+1} = LR;
    else
        print_nodes(P{1},strcat(LR,'0')); %LEFT NODE
        print_nodes(P{2},strcat(LR,'1')); %RIGHT NODE
    end
end

%symb =get_symbol(A{2},'0');
%disp(symb);
function symb = get_symbol(G,code)
        if(strlength(code)==1)
            if(code=='0')
                symb =G{1};
                %return ;%
                %fprintf("SYMBOL=%d \n",G{1});
            else
                %fprintf("SYMBOL=%d \n",G{2});
                symb =G{2};
                %return;
            end
        else   
            if(code(1)=='0')
                %code =code(2:end);
                symb=get_symbol(G{1},code(2:end));
            else
                %code =code(2:end);
                symb=get_symbol(G{2},code(2:end));
            end
        end
end
