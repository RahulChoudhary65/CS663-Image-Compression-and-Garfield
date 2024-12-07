function [Htable, Hcode] = huffman_encoder1(x)
    % Finding the probabilty of each symbol
    %[uq_x,~,idx] = unique(x);
    %freq_x =histcounts(x,1:max(idx)+1);
    %pr_uq_x =freq_x/numel(x);
    
    uq_x =unique(x);
    pr_uq_x =zeros(size(uq_x));
    for i=1:numel(uq_x)
        pr_uq_x(i)=sum(x==uq_x(i))/numel(x);
    end



    % Symbols : uq_x, Probability : pr_uq_x
    d =length(uq_x) -1; % depth of tree

    % Form a dict-using uq_x and prob

    %D = [pr_uq_x',uq_x];

    D =[pr_uq_x', uq_x'];
    D = num2cell(D);
    P={};
    
    for i=1:d
        N= d-i; % current node
        %disp probabilty for each node
        D = sortrows(D,1);
       % fprintf("Node=%d, L=%f, R=%f\n",N,p_s(i,2),p_s(i+1,2));
        % Form a node with the two symbols. Record the bit assignment
        node_symb = {D{2,2},D{1,2}};
        node_prob = D{1,1}+D{2,1};
        %node_code = {D{2,3},D{1,3}};
        D = D(2:end,:);
        D(1,:) = {node_prob,node_symb};


    end
    Htable =D;
    Hcode =0;
         
end
x= [1 8 9 9 7 7 7 7 7 7 8 2 2 2 2 2 3 4  1];
d =length(unique(x));
[A,B]=huffman_encoder1(x);

% P ={'C','D'};
% P ={'B',P};
% P = {P,'R'};
% P = {'A',P};  %{A, {{B, {C,D}}, R} }
% disp(P)
print_nodes(A{2},'');
%T ={2,{{5,7},{9,{4,1}}}};
%print_nodes(T,'');
function print_nodes(P,LR)
    if(~iscell(P))
        fprintf("SYMBOL=%d, Code=%s \n",P,LR);
    else
        print_nodes(P{1},strcat(LR,'0')); %LEFT NODE
        print_nodes(P{2},strcat(LR,'1')); %RIGHT NODE
    end
end

get_symbol(A{2},'110');
function symb= get_symbol(G,code)
    for i=1:strlength(code)
        if(strlength(code)==1)
            if(code=='0')
                %symb =G{1};
                %return ;%
                fprintf("SYMBOL=%d \n",G{1});
            else
                fprintf("SYMBOL=%d \n",G{2});
                %symb =G{2};
                %return;
            end
        else   

            if(i=='0')
                get_symbol(G{1},code(2:end));
            else
                get_symbol(G{2},code(2:end));
            end
        end
    end
end

% function P = print_nodes(P,d)
% for i=1:d
%     if(iscell(P{1}))
%         % loop until the leaf
%         disp(P{2});
%         P=P{1};
%     else
%         disp(P(1))
%         if(~iscell(P{2})) % leaf node
%             disp(P{2})
%         else
%         P=P{2};
%         end
%     end
% end
% end
