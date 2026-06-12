/* Source: connecthandles.sas - %ConnectHandles macro */
/* Tests the no-Connect fallback path where __CanParallel=0 */

%Macro ConnectHandles(ConnectHandles=);
    /* Detect required parallel products */       
    %Global __CanParallel __EndRsubmit;
    Options Source2 ;

    %Let __EndRsubmit=;

    %Let __CanParallel=%Sysfunc(sysprod(connect));
    %If &ConnectHandles.= %Then %Let ConnectHandles=1;

    %If &__CanParallel.=1 %Then %Do;
        *** Step 1a: Required Connect Options *** ;
        %let noobjserver=%quote(-noobjectserver);
        
        /* Get Work path from Master session */
        %Let Master_WorkPath=%Sysfunc(pathname(Work));
        %Put NOTE: Master_WorkPath=&Master_WorkPath.;
        options sascmd = "!sascmd &noobjserver -Work &Master_WorkPath.";

        %Global __MaxHandles __HandlesUsed __HandlesUsedTxt;
        %Let __HandlesUsedTxt=;
        %Let __HandlesUsed=0;

        /* Generate required Handles */
        %Do H=1 %To &ConnectHandles.;
             %Global __Hdle&H;
             %Let __Hdle&H=Free;
             %Put NOTE: Sign on with handle __Hdle&H = &&__Hdle&H;
             Filename F&H TEMP;
        %End;
    %End;
    %Else %Do;
        %Put WARNING: No Connect detected;
        /* Generate empty files if we have no Connect */
        %Do H=1 %To &ConnectHandles.;
             %Global __Hdle&H;
             %Let __Hdle&H=Free;
             Filename F&H TEMP;
        %End;
    %End;

    %Let __MaxHandles=&ConnectHandles.;
%Mend;

/* Call the macro with 3 handles */
%ConnectHandles(ConnectHandles=3);

/* Confirm macro globals were set */
%Put NOTE: __CanParallel=&__CanParallel.;
%Put NOTE: __MaxHandles=&__MaxHandles.;
%Put NOTE: __Hdle1=&__Hdle1.;
%Put NOTE: __Hdle2=&__Hdle2.;
%Put NOTE: __Hdle3=&__Hdle3.;

/* Verify output via a data step */
Data result;
    MaxHandles = &__MaxHandles.;
    CanParallel = &__CanParallel.;
    Handle1 = "&__Hdle1.";
    Handle2 = "&__Hdle2.";
    Handle3 = "&__Hdle3.";
Run;

Proc Print Data=result; Run;
