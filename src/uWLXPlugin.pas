unit uWLXPlugin;

{$I sgmVersions.inc}
{$WARN UNSAFE_TYPE OFF}
{$WARN UNSAFE_CODE OFF}
{$WARN UNSAFE_CAST OFF}

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms,
  Dialogs, Menus, Printers, ShellAPI,
  RichViewCoreEngine, RichViewCore, MarkdownView;

//  онстанты команд Total Commander Lister
const
  LC_COPY       = 1;
  LC_NEWPARAMS  = 2;
  LC_SELECTALL  = 3;
  LC_SETPERCENT = 4;

  LISTPLUGIN_OK    = 0;
  LISTPLUGIN_ERROR = 1;

procedure ListGetDetectString(aDetectString: PAnsiChar; aMaxLen: Integer); stdcall;
function ListLoad(aParentWin: HWND; aFileToLoad: PAnsiChar; aShowFlags: Integer): HWND; stdcall;
function ListLoadW(aParentWin: HWND; aFileToLoad: PWideChar; aShowFlags: Integer): HWND; stdcall;
function ListLoadNext(aParentWin, aListWin: HWND; aFileToLoad: PAnsiChar; aShowFlags: Integer): Integer; stdcall;
function ListLoadNextW(aParentWin, aListWin: HWND; aFileToLoad: PWideChar; aShowFlags: Integer): Integer; stdcall;
procedure ListCloseWindow(aListWin: HWND); stdcall;
function ListSendCommand(aListWin: HWND; aCommand, aParameter: Integer): Integer; stdcall;
function ListPrint(aListWin: HWND; aFileToPrint, aDefPrinter: PAnsiChar; aPrintFlags: Integer; var aMargins: TRect): Integer; stdcall;
function ListPrintW(aListWin: HWND; aFileToPrint, aDefPrinter: PWideChar; aPrintFlags: Integer; var aMargins: TRect): Integer; stdcall;

implementation

uses
  {$IFDEF DELPHI_2009_UP}
  AnsiStrings,
  {$ENDIF}
  {$IFDEF DELPHI_XE2_UP}
  System.Types, System.UITypes,
  {$ELSE}
  Types,
  {$ENDIF}
  Contnrs;

type
  TWLXHostForm = class(TForm)
  private
    fParentWindow: HWND;
    fCurrentFile: string;
    fMarkdownView: TMarkdownView;
    fPopupMenu: TPopupMenu;
    procedure InitPopupMenu;
    procedure OnMenuPopup(Sender: TObject);
    procedure OnMenuCopyClick(Sender: TObject);
    procedure OnMenuSelectAllClick(Sender: TObject);
    procedure OnMenuPrintClick(Sender: TObject);
    procedure OnMenuExportHTMLClick(Sender: TObject);
    procedure OnMDKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure OnMDLinkClick(const aSender: TObject; const aUrl: string);
    function ScrollToAnchor(const aAnchorName: string): Boolean;
  protected
    procedure CreateParams(var aParams: TCreateParams); override;
  public
    constructor CreateHost(const aParentWin: HWND);
    procedure LoadMarkdownFile(const aFileName: string);
    function PrintWithRVPrint(const aDefPrinterName: string; const aLeftMM, aTopMM, aRightMM, aBottomMM: Integer; const aUsePrintDialog: Boolean): Boolean;
    property MDView: TMarkdownView read fMarkdownView;
  end;

var
  GHosts: TObjectList = nil;

function FindHostByHandle(ListWin: HWND): TWLXHostForm;
var
  i: Integer;
begin
  Result := nil;
  if not Assigned(GHosts) then
    Exit;
  for i := 0 to GHosts.Count - 1 do
    if TWLXHostForm(GHosts[i]).Handle = ListWin then
    begin
      Result := TWLXHostForm(GHosts[i]);
      Exit;
    end;
end;

{ TWLXHostForm }

constructor TWLXHostForm.CreateHost(const aParentWin: HWND);
var
  R: TRect;
begin
  fParentWindow := aParentWin;
  inherited CreateNew(nil);

  BorderStyle := bsNone;
  Color := clWindow;

  if Windows.GetClientRect(fParentWindow, R) then
    SetBounds(0, 0, R.Right - R.Left, R.Bottom - R.Top);

  fMarkdownView := TMarkdownView.Create(Self);
  fMarkdownView.Parent := Self;
  fMarkdownView.Align := alClient;
  fMarkdownView.LeftMargin := 16;
  fMarkdownView.RightMargin := 16;
  fMarkdownView.OnKeyDown := OnMDKeyDown;
  fMarkdownView.OnLinkClick := OnMDLinkClick;

  InitPopupMenu;
  fMarkdownView.PopupMenu := fPopupMenu;
end;

procedure TWLXHostForm.CreateParams(var aParams: TCreateParams);
begin
  inherited CreateParams(aParams);
  aParams.Style := WS_CHILD or WS_VISIBLE or WS_CLIPSIBLINGS or WS_CLIPCHILDREN;
  aParams.WndParent := fParentWindow;
end;

procedure TWLXHostForm.InitPopupMenu;

  function AddItem(const ACaption: string; AShortCut: TShortCut; AOnClick: TNotifyEvent): TMenuItem;
  begin
    Result := TMenuItem.Create(fPopupMenu);
    Result.Caption := ACaption;
    Result.ShortCut := AShortCut;
    Result.OnClick := AOnClick;
    fPopupMenu.Items.Add(Result);
  end;

begin
  fPopupMenu := TPopupMenu.Create(Self);
  fPopupMenu.OnPopup := OnMenuPopup;

  AddItem('Copy', ShortCut(Ord('C'), [ssCtrl]), OnMenuCopyClick);
  AddItem('Select All', ShortCut(Ord('A'), [ssCtrl]), OnMenuSelectAllClick);
  AddItem('-', 0, nil);
  AddItem('Print...', ShortCut(Ord('P'), [ssCtrl]), OnMenuPrintClick);
  AddItem('Export to HTML...', 0, OnMenuExportHTMLClick);
end;

procedure TWLXHostForm.OnMenuPopup(Sender: TObject);
begin
  if fPopupMenu.Items.Count > 0 then
    fPopupMenu.Items[0].Enabled := fMarkdownView.SelectionExists;
end;

procedure TWLXHostForm.OnMenuCopyClick(Sender: TObject);
begin
  fMarkdownView.CopyText;
end;

procedure TWLXHostForm.OnMenuSelectAllClick(Sender: TObject);
begin
  fMarkdownView.SelectAll;
end;

procedure TWLXHostForm.OnMenuPrintClick(Sender: TObject);
begin
  PrintWithRVPrint('', 15, 15, 15, 15, True);
end;

procedure TWLXHostForm.OnMenuExportHTMLClick(Sender: TObject);
var
  SaveDlg: TSaveDialog;
  DocTitle: string;
begin
  SaveDlg := TSaveDialog.Create(Self);
  try
    SaveDlg.Filter := 'HTML Document (*.html)|*.html|All Files (*.*)|*.*';
    SaveDlg.DefaultExt := 'html';
    SaveDlg.FileName := ChangeFileExt(ExtractFileName(fCurrentFile), '.html');
    if SaveDlg.Execute then
    begin
      DocTitle := ExtractFileName(fCurrentFile);
      fMarkdownView.SaveHTML(SaveDlg.FileName, DocTitle, 'md_img_', [rvsoOverrideImages]);
    end;
  finally
    SaveDlg.Free;
  end;
end;

procedure TWLXHostForm.LoadMarkdownFile(const aFileName: string);
begin
  fCurrentFile := aFileName;
  fMarkdownView.LoadFromFile(aFileName);
  fMarkdownView.ScrollTo(0);
end;

function TWLXHostForm.ScrollToAnchor(const aAnchorName: string): Boolean;
var
  i: Integer;
  TargetSlug: string;
begin
  Result := False;
  TargetSlug := AnsiLowerCase(Trim(aAnchorName));
  if (TargetSlug <> '') and (TargetSlug[1] = '#') then
    Delete(TargetSlug, 1, 1);

  if TargetSlug = '' then
  begin
    fMarkdownView.ScrollTo(0);
    Result := True;
    Exit;
  end;

  for i := 0 to fMarkdownView.Engine.CheckPointCount - 1 do
    if AnsiLowerCase(fMarkdownView.Engine.CheckPoints[i].Name) = TargetSlug then
    begin
      fMarkdownView.ScrollTo(fMarkdownView.Engine.CheckPoints[i].Y);
      Result := True;
      Exit;
    end;
end;

function TWLXHostForm.PrintWithRVPrint(const aDefPrinterName: string; const aLeftMM, aTopMM, aRightMM, aBottomMM: Integer; const aUsePrintDialog: Boolean): Boolean;
var
  lDocTitle: string;
  lRVPrint: TRVPrint;
  lCollateFlag: Boolean;
  lPrintDlg: TPrintDialog;
  lPagesCount, lPrinterIndex, lFromPage, lToPage, lCopiesCount: Integer;
begin
  Result := False;
  if Printer.Printers.Count = 0 then
    Exit;

  if aDefPrinterName <> '' then
  begin
    lPrinterIndex := Printer.Printers.IndexOf(aDefPrinterName);
    if lPrinterIndex >= 0 then
      Printer.PrinterIndex := lPrinterIndex;
  end;

  lRVPrint := TRVPrint.Create(nil);
  try
    lRVPrint.LeftMarginMM := aLeftMM;
    lRVPrint.TopMarginMM := aTopMM;
    lRVPrint.RightMarginMM := aRightMM;
    lRVPrint.BottomMarginMM := aBottomMM;

    lRVPrint.AssignSource(fMarkdownView);
    lPagesCount := lRVPrint.FormatPages([rvdoImages, rvdoBullets]);
    if lPagesCount <= 0 then
      Exit;

    lFromPage := 1;
    lToPage := lPagesCount;
    lCopiesCount := 1;
    lCollateFlag := True;

    if aUsePrintDialog then
    begin
      lPrintDlg := TPrintDialog.Create(Self);
      try
        lPrintDlg.Options := [poPageNums];
        lPrintDlg.MinPage := 1;
        lPrintDlg.MaxPage := lPagesCount;
        lPrintDlg.FromPage := 1;
        lPrintDlg.ToPage := lPagesCount;
        if not lPrintDlg.Execute then
          Exit;

        // ѕереформатируем под выбранный в диалоге принтер, если пользователь его сменил
        lPagesCount := lRVPrint.FormatPages([rvdoImages, rvdoBullets]);
        if lPagesCount <= 0 then
          Exit;

        if lPrintDlg.PrintRange = prPageNums then
        begin
          lFromPage := lPrintDlg.FromPage;
          lToPage := lPrintDlg.ToPage;
          if lFromPage < 1 then lFromPage := 1;
          if lToPage > lPagesCount then lToPage := lPagesCount;
        end
        else
        begin
          lFromPage := 1;
          lToPage := lPagesCount;
        end;
        lCopiesCount := lPrintDlg.Copies;
        lCollateFlag := lPrintDlg.Collate;
      finally
        lPrintDlg.Free;
      end;
    end;

    lDocTitle := ExtractFileName(fCurrentFile);
    if lDocTitle = '' then
      lDocTitle := 'Markdown Document';

    lRVPrint.PrintPages(lFromPage, lToPage, lDocTitle, lCopiesCount, lCollateFlag);
    Result := True;
  finally
    lRVPrint.Free;
  end;
end;

procedure TWLXHostForm.OnMDKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  // ѕробрасываем Esc (закрыть F3) и Tab (смена панели в Ctrl+Q) в Total Commander
  if (Key = VK_ESCAPE) or (Key = VK_TAB) then
  begin
    PostMessage(fParentWindow, WM_KEYDOWN, Key, 0);
    Exit;
  end;

  // Ctrl+P Ч печать документа
  if (ssCtrl in Shift) and (Key = Ord('P')) then
  begin
    Key := 0;
    PrintWithRVPrint('', 15, 15, 15, 15, True);
  end;
end;

procedure TWLXHostForm.OnMDLinkClick(const aSender: TObject; const aUrl: string);
var
  lTargetFile: string;
begin
  if aUrl = '' then
    Exit;

  // 1. ¬нутренние €корные ссылки (#features, #быстрый-старт и т.д.)
  if aUrl[1] = '#' then
  begin
    ScrollToAnchor(aUrl);
    Exit;
  end;

  // 2. ¬нешние веб-ссылки открываем в браузере
  if (Pos('http://', LowerCase(aUrl)) = 1) or (Pos('https://', LowerCase(aUrl)) = 1) then
  begin
    ShellExecute(Handle, 'open', PChar(aUrl), nil{Parameters}, nil{Directory}, SW_SHOWNORMAL);
    Exit;
  end;

  // 3. ќтносительные локальные Markdown-файлы ([–усский](README.ru.md)) открываем пр€мо в Lister
  lTargetFile := ExpandFileName(ExtractFilePath(fCurrentFile) + StringReplace(aUrl, '/', PathDelim, [rfReplaceAll]));
  if FileExists(lTargetFile) then
    LoadMarkdownFile(lTargetFile)
  else
    ShellExecute(Handle, 'open', PChar(aUrl), nil{Parameters}, nil{Directory}, SW_SHOWNORMAL);
end;

{ Ёкспортируемые функции WLX API }

procedure ListGetDetectString(aDetectString: PAnsiChar; aMaxLen: Integer); stdcall;
begin
  {$IFDEF DELPHI_2009_UP}
  AnsiStrings.StrPLCopy(aDetectString, 'EXT="MD" | EXT="MARKDOWN"', aMaxLen - 1);
  {$ELSE}
  StrPLCopy(aDetectString, 'EXT="MD" | EXT="MARKDOWN"', aMaxLen - 1);
  {$ENDIF}
end;

function ListLoadW(aParentWin: HWND; aFileToLoad: PWideChar; aShowFlags: Integer): HWND; stdcall;
var
  lFileName: string;
  lHost: TWLXHostForm;
begin
  Result := 0;
  try
    lFileName := string(aFileToLoad);
    if not FileExists(lFileName) then
      Exit;

    if not Assigned(GHosts) then
      GHosts := TObjectList.Create(False{aOwnsObjects});

    lHost := TWLXHostForm.CreateHost(aParentWin);
    lHost.Show;
    lHost.LoadMarkdownFile(lFileName);

    GHosts.Add(lHost);
    Result := lHost.Handle;
  except
    Result := 0;
  end;
end;

function ListLoad(aParentWin: HWND; aFileToLoad: PAnsiChar; aShowFlags: Integer): HWND; stdcall;
var
  WName: WideString;
begin
  WName := WideString(string(aFileToLoad));
  Result := ListLoadW(aParentWin, PWideChar(WName), aShowFlags);
end;

function ListLoadNextW(aParentWin, aListWin: HWND; aFileToLoad: PWideChar; aShowFlags: Integer): Integer; stdcall;
var
  lFileName: string;
  lHost: TWLXHostForm;
begin
  Result := LISTPLUGIN_ERROR;
  lHost := FindHostByHandle(aListWin);
  if not Assigned(lHost) then
    Exit;

  lFileName := string(aFileToLoad);
  if not FileExists(lFileName) then
    Exit;

  try
    lHost.LoadMarkdownFile(lFileName);
    Result := LISTPLUGIN_OK;
  except
    Result := LISTPLUGIN_ERROR;
  end;
end;

function ListLoadNext(aParentWin, aListWin: HWND; aFileToLoad: PAnsiChar; aShowFlags: Integer): Integer; stdcall;
var
  WName: WideString;
begin
  WName := WideString(string(aFileToLoad));
  Result := ListLoadNextW(aParentWin, aListWin, PWideChar(WName), aShowFlags);
end;

procedure ListCloseWindow(aListWin: HWND); stdcall;
var
  lHost: TWLXHostForm;
begin
  lHost := FindHostByHandle(aListWin);
  if Assigned(lHost) then
  begin
    GHosts.Remove(lHost);
    lHost.Free;
  end;
  if Assigned(GHosts) and (GHosts.Count = 0) then
  begin
    GHosts.Free;
    GHosts := nil;
  end;
end;

function ListSendCommand(aListWin: HWND; aCommand, aParameter: Integer): Integer; stdcall;
var
  lHost: TWLXHostForm;
begin
  Result := LISTPLUGIN_ERROR;
  lHost := FindHostByHandle(aListWin);
  if not Assigned(lHost) then
    Exit;

  case aCommand of
    LC_COPY:
      begin
        lHost.MDView.CopyText;
        Result := LISTPLUGIN_OK;
      end;
    LC_SELECTALL:
      begin
        lHost.MDView.SelectAll;
        Result := LISTPLUGIN_OK;
      end;
  end;
end;

function ListPrintW(aListWin: HWND; aFileToPrint, aDefPrinter: PWideChar; aPrintFlags: Integer; var aMargins: TRect): Integer; stdcall;
var
  Host: TWLXHostForm;
  LM, TM, RM, BM: Integer;
begin
  Result := LISTPLUGIN_ERROR;
  Host := FindHostByHandle(aListWin);
  if not Assigned(Host) then
    Exit;

  // Total Commander передаЄт отступы в мм (если не заданы Ч ставим 15 мм)
  if (aMargins.Left > 0) and (aMargins.Left < 100) then LM := aMargins.Left else LM := 15;
  if (aMargins.Top > 0) and (aMargins.Top < 100) then TM := aMargins.Top else TM := 15;
  if (aMargins.Right > 0) and (aMargins.Right < 100) then RM := aMargins.Right else RM := 15;
  if (aMargins.Bottom > 0) and (aMargins.Bottom < 100) then BM := aMargins.Bottom else BM := 15;

  try
    if Host.PrintWithRVPrint(string(aDefPrinter), LM, TM, RM, BM, False) then
      Result := LISTPLUGIN_OK;
  except
    Result := LISTPLUGIN_ERROR;
  end;
end;

function ListPrint(aListWin: HWND; aFileToPrint, aDefPrinter: PAnsiChar; aPrintFlags: Integer; var aMargins: TRect): Integer; stdcall;
var
  WFile, WPrinter: WideString;
begin
  WFile := WideString(string(aFileToPrint));
  WPrinter := WideString(string(aDefPrinter));
  Result := ListPrintW(aListWin, PWideChar(WFile), PWideChar(WPrinter), aPrintFlags, aMargins);
end;

end.
