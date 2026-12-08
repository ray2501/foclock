unit main;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, Menus, ExtCtrls,
  StdCtrls, Math;

type

  { TForm1 }

  TForm1 = class(TForm)
    Label1: TLabel;
    MenuItem1: TMenuItem;
    PopupMenu1: TPopupMenu;
    Timer1: TTimer;
    procedure FormCloseQuery(Sender: TObject; var CanClose: boolean);
    procedure FormCreate(Sender: TObject);
    procedure FormMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: integer);
    procedure FormMouseMove(Sender: TObject; Shift: TShiftState; X, Y: integer);
    procedure FormMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: integer);
    procedure FormPaint(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure MenuItem1Click(Sender: TObject);
  private
    FDragging: boolean;
    FDragOffset: TPoint;

    procedure DrawHand(MyCanvas: TCanvas; cx, cy, lengthPx: integer;
      angleRad: double; widthPx: integer; mycolor: TColor);
  public

  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

{ TForm1 }

procedure TForm1.FormCreate(Sender: TObject);
begin
  DoubleBuffered := True;
  Width := 350;
  Height := 450;
end;

procedure TForm1.FormMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: integer);
begin
  if Button = mbLeft then
  begin
    FDragging := True;
    FDragOffset := Point(X, Y);
  end;
end;

procedure TForm1.FormMouseMove(Sender: TObject; Shift: TShiftState; X, Y: integer);
begin
  if FDragging then
  begin
    Left := Left + (X - FDragOffset.X);
    Top := Top + (Y - FDragOffset.Y);
  end;
end;

procedure TForm1.FormMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: integer);
begin
  if Button = mbLeft then
    FDragging := False;
end;

procedure TForm1.FormCloseQuery(Sender: TObject; var CanClose: boolean);
begin
  if MessageDlg('Do you really want to close?', mtConfirmation,
    [mbYes, mbNo], 0) = mrNo then
    CanClose := False;
end;

procedure TForm1.Timer1Timer(Sender: TObject);
begin
  Invalidate;
end;

procedure TForm1.DrawHand(MyCanvas: TCanvas; cx, cy, lengthPx: integer;
  angleRad: double; widthPx: integer; mycolor: TColor);
var
  xEnd, yEnd: integer;
begin
  xEnd := cx + Round(lengthPx * Cos(angleRad - Pi / 2));
  yEnd := cy + Round(lengthPx * Sin(angleRad - Pi / 2));

  MyCanvas.Pen.Color := mycolor;
  MyCanvas.Pen.Width := widthPx;
  MyCanvas.MoveTo(cx, cy);
  MyCanvas.LineTo(xEnd, yEnd);
end;

procedure TForm1.FormPaint(Sender: TObject);
var
  h, m, s, ms: word;
  cx, cy, radius, i: integer;
  angle, secAngle, minAngle, hourAngle: double;
  xOuter, yOuter, xInner, yInner: integer;
begin
  DecodeTime(Now, h, m, s, ms);

  cx := ClientWidth div 2;
  cy := (ClientHeight - 100) div 2;
  radius := (Min(ClientWidth, ClientHeight) div 2) - 5;
  if radius < 5 then Exit;

  Canvas.Brush.Color := clWhite;
  Canvas.Pen.Color := clSilver;
  Canvas.Pen.Width := 3;
  Canvas.Ellipse(cx - radius, cy - radius, cx + radius, cy + radius);

  for i := 0 to 11 do
  begin
    angle := i * (2 * Pi / 12);
    xOuter := cx + Round(radius * 0.95 * Cos(angle));
    yOuter := cy + Round(radius * 0.95 * Sin(angle));
    xInner := cx + Round(radius * 0.8 * Cos(angle));
    yInner := cy + Round(radius * 0.8 * Sin(angle));

    Canvas.Pen.Color := clBlack;
    if (i mod 3) = 0 then
      Canvas.Pen.Width := 3
    else
      Canvas.Pen.Width := 1;

    Canvas.MoveTo(xInner, yInner);
    Canvas.LineTo(xOuter, yOuter);
  end;

  secAngle := (s + ms / 1000.0) * (2 * Pi / 60.0);
  minAngle := (m + s / 60.0) * (2 * Pi / 60.0);
  hourAngle := ((h mod 12) + m / 60.0 + s / 3600.0) * (2 * Pi / 12.0);

  DrawHand(Canvas, cx, cy, Round(radius * 0.50), hourAngle, 6, clBlack);
  DrawHand(Canvas, cx, cy, Round(radius * 0.65), minAngle, 4, clBlue);
  DrawHand(Canvas, cx, cy, Round(radius * 0.85), secAngle, 2, clRed);

  Canvas.Pen.Color := clTeal;
  Canvas.Pen.Width := 1;
  Canvas.Brush.Color := clGreen;
  Canvas.Brush.Style := bsSolid;
  Canvas.Rectangle(4, 354, 346, 446);

  Label1.Caption := TimeToStr(Now);
end;

procedure TForm1.MenuItem1Click(Sender: TObject);
begin
  Close;
end;

end.
