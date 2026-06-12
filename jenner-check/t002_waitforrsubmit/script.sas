/* Source: waitforrsubmit.sas - %WaitForRsubmit macro */
/* Tests the %WaitForRsubmit cleanup path (graceful no-connect) */

%Macro ConnectHandles(ConnectHandles=);
    %Global __CanParallel __EndRsubmit;
    %Let __EndRsubmit=;
    %Let __CanParallel=%Sysfunc(sysprod(connect));
    %If &ConnectHandles.= %Then %Let ConnectHandles=1;
    %If &__CanParallel.=1 %Then %Do;
        %let noobjserver=%quote(-noobjectserver);
        %Let Master_WorkPath=%Sysfunc(pathname(Work));
        options sascmd = "!sascmd &noobjserver -Work &Master_WorkPath.";
        %Global __MaxHandles __HandlesUsed __HandlesUsedTxt;
        %Let __HandlesUsedTxt=;
        %Let __HandlesUsed=0;
        %Do H=1 %To &ConnectHandles.;
             %Global __Hdle&H;
             %Let __Hdle&H=Free;
             Filename F&H TEMP;
        %End;
    %End;
    %Else %Do;
        %Put WARNING: No Connect detected;
        %Do H=1 %To &ConnectHandles.;
             %Global __Hdle&H;
             %Let __Hdle&H=Free;
             Filename F&H TEMP;
        %End;
    %End;
    %Let __MaxHandles=&ConnectHandles.;
%Mend;

%Macro WaitForRsubmit(Type=);
    %If &__CanParallel.=1 %Then %Do;
        %Let Type=%Sysfunc(CoalesceC(&Type., _all_));
        waitfor &Type. &__HandlesUsedTxt.;
    %End;

    %Put NOTE: Unassign used Handles;
    %Do F=1 %To &__MaxHandles.;
        %Let __Hdle&F=Free;
        %Let __HandlesUsedTxt=;
        %Let __HandlesUsed=0;
    %End;
%Mend;

/* Initialise 2 handles */
%ConnectHandles(ConnectHandles=2);

%Put NOTE: Before WaitForRsubmit: Handle1=&__Hdle1. Handle2=&__Hdle2.;

/* Call WaitForRsubmit to simulate cleanup after parallel step */
%WaitForRsubmit;

%Put NOTE: After WaitForRsubmit: Handle1=&__Hdle1. Handle2=&__Hdle2.;
%Put NOTE: HandlesUsed=&__HandlesUsed.;
%Put NOTE: HandlesUsedTxt=&__HandlesUsedTxt.;

/* Capture state in a dataset */
Data cleanup_check;
    Length Phase $20.;
    Phase = "After WaitForRsubmit";
    MaxHandles = &__MaxHandles.;
    HandlesUsed = &__HandlesUsed.;
    Handle1 = "&__Hdle1.";
    Handle2 = "&__Hdle2.";
Run;

Proc Print Data=cleanup_check; Run;
