library MarkdownViewTCPlugin;

{$I sgmVersions.inc}

{$IFDEF WIN64}
  {$E wlx64}
{$ELSE}
  {$E wlx}
{$ENDIF}

uses
  Windows,
  SysUtils,
  Classes,
  uWLXPlugin in 'src\uWLXPlugin.pas';

exports
  ListGetDetectString,
  ListLoad,
  ListLoadW,
  ListLoadNext,
  ListLoadNextW,
  ListCloseWindow,
  ListSendCommand,
  ListPrint,
  ListPrintW;

begin
end.

