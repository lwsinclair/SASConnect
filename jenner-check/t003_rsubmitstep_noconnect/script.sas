/* Source: rsubmitstep.sas — no-Connect stub-write path */
/* Exercises the file-write logic from %RsubmitStep when __CanParallel=0 */

/* Test the TEMP file mechanism used by the macro:
   when SAS/CONNECT is unavailable, %RsubmitStep writes a stub DATA step
   to the FILENAME TEMP handle. This bundle verifies Jenner handles
   that file-write pattern. */

%Global __CanParallel __MaxHandles __HandlesUsed __HandlesUsedTxt;
%Let __CanParallel = 0;
%Let __MaxHandles  = 1;
%Let __HandlesUsed = 0;
%Let __HandlesUsedTxt = ;
%Global __Hdle1;
%Let __Hdle1 = Free;
Filename F1 TEMP;

/* Write a stub script (the same PUT statements %RsubmitStep generates) */
Data _Null_;
    File F1;
    Put "Data _null_; "; 
    Put "Put 'NOTE: No SAS/Connect Detected - no RSUBMIT';";
    Put "Run;";
Run;

/* Read the stub back to verify it was written */
Data stub_content;
    Length line $200.;
    Infile F1;
    Input line $;
Run;

Proc Print Data=stub_content;
    Title "Stub SAS code written by RsubmitStep (no-Connect path)";
Run;
