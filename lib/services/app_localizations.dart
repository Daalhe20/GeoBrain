// ─────────────────────────────────────────────────────────────────────────────
// AppLocalizations — sistema de traducción sin dependencias externas
// Idiomas: es, en, fr, it, de
// ─────────────────────────────────────────────────────────────────────────────

class AppLocalizations {
  final String languageCode;
  const AppLocalizations(this.languageCode);

  static const supported = ['es', 'en', 'fr', 'it', 'de'];

  static const _flagMap = {
    'es': '🇪🇸', 'en': '🇬🇧', 'fr': '🇫🇷', 'it': '🇮🇹', 'de': '🇩🇪',
  };

  static const _nameMap = {
    'es': 'Español', 'en': 'English', 'fr': 'Français',
    'it': 'Italiano', 'de': 'Deutsch',
  };

  String get flag => _flagMap[languageCode] ?? '🌍';
  String get languageName => _nameMap[languageCode] ?? languageCode;

  // ── Helper interno ────────────────────────────────────────────────────────
  String _t(Map<String, String> map) => map[languageCode] ?? map['es'] ?? '';

  // ══════════════════════════════════════════════════════════════════════════
  // LOGIN
  // ══════════════════════════════════════════════════════════════════════════
  String get appTagline => _t({
    'es': 'Conviértete en un maestro',
    'en': 'Become a master',
    'fr': 'Devenez un maître',
    'it': 'Diventa un maestro',
    'de': 'Werde ein Meister',
  });
  String get tabLogin => _t({
    'es': 'Entrar', 'en': 'Login', 'fr': 'Connexion',
    'it': 'Accedi', 'de': 'Anmelden',
  });
  String get tabRegister => _t({
    'es': 'Registro', 'en': 'Register', 'fr': 'Inscription',
    'it': 'Registrati', 'de': 'Registrieren',
  });
  String get fieldEmail => _t({
    'es': 'Email', 'en': 'Email', 'fr': 'E-mail',
    'it': 'Email', 'de': 'E-Mail',
  });
  String get fieldPassword => _t({
    'es': 'Contraseña', 'en': 'Password', 'fr': 'Mot de passe',
    'it': 'Password', 'de': 'Passwort',
  });
  String get fieldRepeatPassword => _t({
    'es': 'Repite la contraseña', 'en': 'Repeat password',
    'fr': 'Répétez le mot de passe', 'it': 'Ripeti la password',
    'de': 'Passwort wiederholen',
  });
  String get fieldUsername => _t({
    'es': 'Nombre de usuario', 'en': 'Username', 'fr': 'Nom d\'utilisateur',
    'it': 'Nome utente', 'de': 'Benutzername',
  });
  String get btnLogin => _t({
    'es': 'Entrar', 'en': 'Login', 'fr': 'Se connecter',
    'it': 'Accedi', 'de': 'Anmelden',
  });
  String get btnRegister => _t({
    'es': 'Crear cuenta', 'en': 'Create account', 'fr': 'Créer un compte',
    'it': 'Crea account', 'de': 'Konto erstellen',
  });
  String get btnForgotPassword => _t({
    'es': '¿Olvidaste tu contraseña?', 'en': 'Forgot your password?',
    'fr': 'Mot de passe oublié ?', 'it': 'Password dimenticata?',
    'de': 'Passwort vergessen?',
  });
  String get dialogRecoverTitle => _t({
    'es': 'Recuperar contraseña', 'en': 'Recover password',
    'fr': 'Récupérer le mot de passe', 'it': 'Recupera password',
    'de': 'Passwort wiederherstellen',
  });
  String get dialogRecoverSub => _t({
    'es': 'Te enviaremos un enlace a tu email',
    'en': 'We will send you a link to your email',
    'fr': 'Nous vous enverrons un lien par e-mail',
    'it': 'Ti invieremo un link alla tua email',
    'de': 'Wir senden dir einen Link per E-Mail',
  });
  String get btnSend => _t({
    'es': 'Enviar', 'en': 'Send', 'fr': 'Envoyer',
    'it': 'Invia', 'de': 'Senden',
  });
  String get btnCancel => _t({
    'es': 'Cancelar', 'en': 'Cancel', 'fr': 'Annuler',
    'it': 'Annulla', 'de': 'Abbrechen',
  });
  String get safePrivate => _t({
    'es': 'Seguro · Privado', 'en': 'Secure · Private',
    'fr': 'Sécurisé · Privé', 'it': 'Sicuro · Privato',
    'de': 'Sicher · Privat',
  });
  String get errorFillAll => _t({
    'es': 'Completa todos los campos', 'en': 'Fill in all fields',
    'fr': 'Remplissez tous les champs', 'it': 'Compila tutti i campi',
    'de': 'Alle Felder ausfüllen',
  });
  String get errorPasswordMismatch => _t({
    'es': 'Las contraseñas no coinciden', 'en': 'Passwords do not match',
    'fr': 'Les mots de passe ne correspondent pas',
    'it': 'Le password non corrispondono',
    'de': 'Passwörter stimmen nicht überein',
  });
  String get errorPasswordLength => _t({
    'es': 'Mínimo 6 caracteres', 'en': 'Minimum 6 characters',
    'fr': 'Minimum 6 caractères', 'it': 'Minimo 6 caratteri',
    'de': 'Mindestens 6 Zeichen',
  });
  String get errorWrongCredentials => _t({
    'es': 'Email o contraseña incorrectos',
    'en': 'Incorrect email or password',
    'fr': 'Email ou mot de passe incorrect',
    'it': 'Email o password errati',
    'de': 'Falsche E-Mail oder Passwort',
  });
  String get successEmailSent => _t({
    'es': 'Email enviado. Revisa tu bandeja.',
    'en': 'Email sent. Check your inbox.',
    'fr': 'E-mail envoyé. Vérifiez votre boîte.',
    'it': 'Email inviata. Controlla la tua casella.',
    'de': 'E-Mail gesendet. Prüfe deinen Posteingang.',
  });
  String get errorEmailNotFound => _t({
    'es': 'No se encontró ninguna cuenta con ese email.',
    'en': 'No account found with that email.',
    'fr': 'Aucun compte trouvé avec cet e-mail.',
    'it': 'Nessun account trovato con quella email.',
    'de': 'Kein Konto mit dieser E-Mail gefunden.',
  });

  // ══════════════════════════════════════════════════════════════════════════
  // MENÚ PRINCIPAL
  // ══════════════════════════════════════════════════════════════════════════
  String get hello => _t({
    'es': 'Hola', 'en': 'Hello', 'fr': 'Bonjour',
    'it': 'Ciao', 'de': 'Hallo',
  });
  String get menuPuzzles => _t({
    'es': 'Puzzles', 'en': 'Puzzles', 'fr': 'Puzzles',
    'it': 'Puzzle', 'de': 'Puzzles',
  });
  String get menuPuzzlesSub => _t({
    'es': 'Resuelve imágenes pieza a pieza',
    'en': 'Solve images piece by piece',
    'fr': 'Résolvez des images pièce par pièce',
    'it': 'Risolvi immagini pezzo per pezzo',
    'de': 'Löse Bilder Stück für Stück',
  });
  String get menuFlags => _t({
    'es': 'Banderas', 'en': 'Flags', 'fr': 'Drapeaux',
    'it': 'Bandiere', 'de': 'Flaggen',
  });
  String get menuFlagsSub => _t({
    'es': '¿De qué país es esta bandera?',
    'en': 'Which country does this flag belong to?',
    'fr': 'À quel pays appartient ce drapeau ?',
    'it': 'Di quale paese è questa bandiera?',
    'de': 'Zu welchem Land gehört diese Flagge?',
  });
  String get menuCapitals => _t({
    'es': 'Capitales', 'en': 'Capitals', 'fr': 'Capitales',
    'it': 'Capitali', 'de': 'Hauptstädte',
  });
  String get menuCapitalsSub => _t({
    'es': '¿A qué país pertenece esta capital?',
    'en': 'Which country does this capital belong to?',
    'fr': 'À quel pays appartient cette capitale ?',
    'it': 'A quale paese appartiene questa capitale?',
    'de': 'Zu welchem Land gehört diese Hauptstadt?',
  });
  String get menuWorldle => _t({
    'es': 'Worldle', 'en': 'Worldle', 'fr': 'Worldle',
    'it': 'Worldle', 'de': 'Worldle',
  });
  String get menuWorldleSub => _t({
    'es': 'Adivina el país por sus pistas',
    'en': 'Guess the country from clues',
    'fr': 'Devinez le pays grâce aux indices',
    'it': 'Indovina il paese dagli indizi',
    'de': 'Errate das Land anhand von Hinweisen',
  });
  String get menuWorldMarket => _t({
    'es': 'World Market', 'en': 'World Market', 'fr': 'World Market',
    'it': 'World Market', 'de': 'World Market',
  });
  String get menuWorldMarketSub => _t({
    'es': '¿Cuál tiene más habitantes?\n¡Sin fallar o empiezas de cero!',
    'en': 'Which has more inhabitants?\nDon\'t fail or start over!',
    'fr': 'Lequel a le plus d\'habitants ?\nNe ratez pas ou recommencez !',
    'it': 'Quale ha più abitanti?\nNon sbagliare o ricomincia!',
    'de': 'Welches hat mehr Einwohner?\nNicht falsch liegen oder neu starten!',
  });

  // ══════════════════════════════════════════════════════════════════════════
  // PERFIL / AJUSTES
  // ══════════════════════════════════════════════════════════════════════════
  String get editProfile => _t({
    'es': 'Editar perfil', 'en': 'Edit profile', 'fr': 'Modifier le profil',
    'it': 'Modifica profilo', 'de': 'Profil bearbeiten',
  });
  String get settings => _t({
    'es': 'Ajustes', 'en': 'Settings', 'fr': 'Paramètres',
    'it': 'Impostazioni', 'de': 'Einstellungen',
  });
  String get language => _t({
    'es': 'Idioma', 'en': 'Language', 'fr': 'Langue',
    'it': 'Lingua', 'de': 'Sprache',
  });
  String get selectLanguage => _t({
    'es': 'Selecciona idioma', 'en': 'Select language',
    'fr': 'Sélectionner la langue', 'it': 'Seleziona lingua',
    'de': 'Sprache auswählen',
  });
  String get logout => _t({
    'es': 'Cerrar sesión', 'en': 'Log out', 'fr': 'Se déconnecter',
    'it': 'Disconnettersi', 'de': 'Abmelden',
  });
  String get logoutConfirmTitle => _t({
    'es': '¿Cerrar sesión?', 'en': 'Log out?', 'fr': 'Se déconnecter ?',
    'it': 'Disconnettersi?', 'de': 'Abmelden?',
  });
  String get logoutConfirmSub => _t({
    'es': 'Tu progreso está guardado en la nube.',
    'en': 'Your progress is saved in the cloud.',
    'fr': 'Votre progression est sauvegardée dans le cloud.',
    'it': 'I tuoi progressi sono salvati nel cloud.',
    'de': 'Dein Fortschritt ist in der Cloud gespeichert.',
  });
  String get btnLogout => _t({
    'es': 'Salir', 'en': 'Log out', 'fr': 'Déconnecter',
    'it': 'Esci', 'de': 'Abmelden',
  });
  String get saveChanges => _t({
    'es': 'Guardar cambios', 'en': 'Save changes', 'fr': 'Enregistrer',
    'it': 'Salva modifiche', 'de': 'Änderungen speichern',
  });
  String get saved => _t({
    'es': '¡Guardado!', 'en': 'Saved!', 'fr': 'Enregistré !',
    'it': 'Salvato!', 'de': 'Gespeichert!',
  });
  String get profileUpdated => _t({
    'es': 'Perfil actualizado', 'en': 'Profile updated',
    'fr': 'Profil mis à jour', 'it': 'Profilo aggiornato',
    'de': 'Profil aktualisiert',
  });
  String get errorNameEmpty => _t({
    'es': 'El nombre no puede estar vacío',
    'en': 'Name cannot be empty',
    'fr': 'Le nom ne peut pas être vide',
    'it': 'Il nome non può essere vuoto',
    'de': 'Name darf nicht leer sein',
  });
  String get errorNameShort => _t({
    'es': 'Mínimo 3 caracteres', 'en': 'Minimum 3 characters',
    'fr': 'Minimum 3 caractères', 'it': 'Minimo 3 caratteri',
    'de': 'Mindestens 3 Zeichen',
  });

  // ══════════════════════════════════════════════════════════════════════════
  // JUEGO / PUZZLE
  // ══════════════════════════════════════════════════════════════════════════
  String get level => _t({
    'es': 'Nivel', 'en': 'Level', 'fr': 'Niveau',
    'it': 'Livello', 'de': 'Level',
  });
  String get pieces => _t({
    'es': 'piezas', 'en': 'pieces', 'fr': 'pièces',
    'it': 'pezzi', 'de': 'Teile',
  });
  String get moves => _t({
    'es': 'Movimientos', 'en': 'Moves', 'fr': 'Mouvements',
    'it': 'Mosse', 'de': 'Züge',
  });
  String get difficulty => _t({
    'es': 'Dificultad', 'en': 'Difficulty', 'fr': 'Difficulté',
    'it': 'Difficoltà', 'de': 'Schwierigkeit',
  });
  String get diffEasy => _t({
    'es': 'Fácil', 'en': 'Easy', 'fr': 'Facile',
    'it': 'Facile', 'de': 'Einfach',
  });
  String get diffNormal => _t({
    'es': 'Normal', 'en': 'Normal', 'fr': 'Normal',
    'it': 'Normale', 'de': 'Normal',
  });
  String get diffMedium => _t({
    'es': 'Medio', 'en': 'Medium', 'fr': 'Moyen',
    'it': 'Medio', 'de': 'Mittel',
  });
  String get diffHard => _t({
    'es': 'Difícil', 'en': 'Hard', 'fr': 'Difficile',
    'it': 'Difficile', 'de': 'Schwer',
  });
  String get diffExpert => _t({
    'es': 'Experto', 'en': 'Expert', 'fr': 'Expert',
    'it': 'Esperto', 'de': 'Experte',
  });
  String get levelComplete => _t({
    'es': '¡NIVEL COMPLETADO!', 'en': 'LEVEL COMPLETE!',
    'fr': 'NIVEAU TERMINÉ !', 'it': 'LIVELLO COMPLETATO!',
    'de': 'LEVEL ABGESCHLOSSEN!',
  });
  String get btnMap => _t({
    'es': 'Mapa', 'en': 'Map', 'fr': 'Carte',
    'it': 'Mappa', 'de': 'Karte',
  });
  String get btnImprove => _t({
    'es': 'Mejorar', 'en': 'Improve', 'fr': 'Améliorer',
    'it': 'Migliorare', 'de': 'Verbessern',
  });
  String get btnPlayAgain => _t({
    'es': 'Jugar de nuevo', 'en': 'Play again', 'fr': 'Rejouer',
    'it': 'Gioca ancora', 'de': 'Nochmal spielen',
  });
  String get preparingPuzzle => _t({
    'es': 'Preparando puzzle...', 'en': 'Preparing puzzle...',
    'fr': 'Préparation du puzzle...', 'it': 'Preparazione puzzle...',
    'de': 'Puzzle wird vorbereitet...',
  });
  String get loadingImage => _t({
    'es': 'Cargando imagen...', 'en': 'Loading image...',
    'fr': 'Chargement de l\'image...', 'it': 'Caricamento immagine...',
    'de': 'Bild wird geladen...',
  });
  String get choosePhoto => _t({
    'es': 'Elegir foto de la galería', 'en': 'Choose photo from gallery',
    'fr': 'Choisir une photo de la galerie',
    'it': 'Scegli foto dalla galleria',
    'de': 'Foto aus Galerie wählen',
  });
  String get loadImage => _t({
    'es': 'Cargar imagen', 'en': 'Load image', 'fr': 'Charger l\'image',
    'it': 'Carica immagine', 'de': 'Bild laden',
  });
  String get retry => _t({
    'es': 'Reintentar', 'en': 'Retry', 'fr': 'Réessayer',
    'it': 'Riprova', 'de': 'Wiederholen',
  });
  String get complete => _t({
    'es': '✅ ¡Completo!', 'en': '✅ Complete!', 'fr': '✅ Terminé !',
    'it': '✅ Completato!', 'de': '✅ Fertig!',
  });
  String get nextPiece => _t({
    'es': 'Siguiente', 'en': 'Next', 'fr': 'Suivant',
    'it': 'Prossimo', 'de': 'Weiter',
  });
  String get currentPiece => _t({
    'es': 'Pieza actual', 'en': 'Current piece', 'fr': 'Pièce actuelle',
    'it': 'Pezzo attuale', 'de': 'Aktuelles Teil',
  });
  String get repositioning => _t({
    'es': 'Recolocando', 'en': 'Repositioning', 'fr': 'Repositionnement',
    'it': 'Riposizionamento', 'de': 'Neupositionierung',
  });
  String get tapBoardCell => _t({
    'es': 'Toca una celda del tablero',
    'en': 'Tap a board cell',
    'fr': 'Appuyez sur une cellule du tableau',
    'it': 'Tocca una cella del tabellone',
    'de': 'Tippe auf eine Zelle',
  });
  String get tapToGrab => _t({
    'es': '👆 Pulsa para coger', 'en': '👆 Tap to grab',
    'fr': '👆 Appuyez pour saisir', 'it': '👆 Tocca per prendere',
    'de': '👆 Tippen zum Nehmen',
  });
  String get noPiecesQueue => _t({
    'es': 'Sin piezas en cola', 'en': 'No pieces in queue',
    'fr': 'Aucune pièce en file', 'it': 'Nessun pezzo in coda',
    'de': 'Keine Teile in der Warteschlange',
  });
  String get movePieceFromBoard => _t({
    'es': 'Toca una pieza del tablero\npara moverla',
    'en': 'Tap a piece on the board\nto move it',
    'fr': 'Appuyez sur une pièce du plateau\npour la déplacer',
    'it': 'Tocca un pezzo sul tabellone\nper spostarlo',
    'de': 'Tippe auf ein Teil auf dem Brett\num es zu verschieben',
  });
  String get rewards => _t({
    'es': 'RECOMPENSAS', 'en': 'REWARDS', 'fr': 'RÉCOMPENSES',
    'it': 'RICOMPENSE', 'de': 'BELOHNUNGEN',
  });
  String get boardSize => _t({
    'es': 'Tablero', 'en': 'Board', 'fr': 'Plateau',
    'it': 'Tabellone', 'de': 'Brett',
  });

  // Estrellas
  String get starsPerfect => _t({
    'es': '¡Perfecto!', 'en': 'Perfect!', 'fr': 'Parfait !',
    'it': 'Perfetto!', 'de': 'Perfekt!',
  });
  String get starsExcellent => _t({
    'es': '¡Excelente!', 'en': 'Excellent!', 'fr': 'Excellent !',
    'it': 'Eccellente!', 'de': 'Ausgezeichnet!',
  });
  String get starsGood => _t({
    'es': '¡Bien!', 'en': 'Good!', 'fr': 'Bien !',
    'it': 'Bene!', 'de': 'Gut!',
  });
  String get starsCompleted => _t({
    'es': 'Completado', 'en': 'Completed', 'fr': 'Terminé',
    'it': 'Completato', 'de': 'Abgeschlossen',
  });
  String get starsAchieved => _t({
    'es': 'Conseguido', 'en': 'Achieved', 'fr': 'Accompli',
    'it': 'Raggiunto', 'de': 'Erreicht',
  });

  // ══════════════════════════════════════════════════════════════════════════
  // MAPA
  // ══════════════════════════════════════════════════════════════════════════
  String get loadingMap => _t({
    'es': 'Cargando mapa...', 'en': 'Loading map...', 'fr': 'Chargement de la carte...',
    'it': 'Caricamento mappa...', 'de': 'Karte wird geladen...',
  });
  String get lockedLevel => _t({
    'es': '🔒 Completa el nivel anterior primero',
    'en': '🔒 Complete the previous level first',
    'fr': '🔒 Terminez le niveau précédent d\'abord',
    'it': '🔒 Completa prima il livello precedente',
    'de': '🔒 Schließe zuerst das vorherige Level ab',
  });

  // ══════════════════════════════════════════════════════════════════════════
  // TRIVIA (BANDERAS / CAPITALES)
  // ══════════════════════════════════════════════════════════════════════════
  String get triviaScore => _t({
    'es': 'Puntuación', 'en': 'Score', 'fr': 'Score',
    'it': 'Punteggio', 'de': 'Punkte',
  });
  String get triviaStreak => _t({
    'es': 'Racha', 'en': 'Streak', 'fr': 'Série',
    'it': 'Serie', 'de': 'Serie',
  });
  String get triviaRecord => _t({
    'es': 'Récord', 'en': 'Record', 'fr': 'Record',
    'it': 'Record', 'de': 'Rekord',
  });
  String get triviaGameOver => _t({
    'es': '¡GAME OVER!', 'en': 'GAME OVER!', 'fr': 'PARTIE TERMINÉE !',
    'it': 'GAME OVER!', 'de': 'SPIEL VORBEI!',
  });
  String get triviaNewRecord => _t({
    'es': '🎉 ¡Nuevo récord!', 'en': '🎉 New record!',
    'fr': '🎉 Nouveau record !', 'it': '🎉 Nuovo record!',
    'de': '🎉 Neuer Rekord!',
  });
  String get triviaCorrect => _t({
    'es': '¡Correcto!', 'en': 'Correct!', 'fr': 'Correct !',
    'it': 'Corretto!', 'de': 'Richtig!',
  });
  String get triviaWrong => _t({
    'es': 'Incorrecto', 'en': 'Wrong', 'fr': 'Incorrect',
    'it': 'Sbagliato', 'de': 'Falsch',
  });
  String get triviaTimeUp => _t({
    'es': '¡Tiempo!', 'en': 'Time\'s up!', 'fr': 'Temps écoulé !',
    'it': 'Tempo scaduto!', 'de': 'Zeit abgelaufen!',
  });
  String get triviaFlagQuestion => _t({
    'es': '¿De qué país es esta bandera?',
    'en': 'Which country does this flag belong to?',
    'fr': 'À quel pays appartient ce drapeau ?',
    'it': 'Di quale paese è questa bandiera?',
    'de': 'Zu welchem Land gehört diese Flagge?',
  });
  String get triviaCapitalQuestion => _t({
    'es': '¿A qué país pertenece esta capital?',
    'en': 'Which country does this capital belong to?',
    'fr': 'À quel pays appartient cette capitale ?',
    'it': 'A quale paese appartiene questa capitale?',
    'de': 'Zu welchem Land gehört diese Hauptstadt?',
  });
  String get loadingImageSub => _t({
    'es': 'Puede tardar unos segundos',
    'en': 'It may take a few seconds',
    'fr': 'Cela peut prendre quelques secondes',
    'it': 'Potrebbe richiedere alcuni secondi',
    'de': 'Es kann einige Sekunden dauern',
  });
  String get remaining => _t({
    'es': 'quedan', 'en': 'remaining', 'fr': 'restants',
    'it': 'rimasti', 'de': 'verbleibend',
  });
  String get remaining2 => _t({
    'es': 'Quedan', 'en': 'Left', 'fr': 'Restants',
    'it': 'Rimasti', 'de': 'Verbleibend',
  });
  String levelUpMessage(int level, int lupas) => _t({
    'es': '¡Subiste al nivel $level! +$lupas 🔍',
    'en': 'You reached level $level! +$lupas 🔍',
    'fr': 'Vous avez atteint le niveau $level ! +$lupas 🔍',
    'it': 'Hai raggiunto il livello $level! +$lupas 🔍',
    'de': 'Du hast Level $level erreicht! +$lupas 🔍',
  });

  // ── TRIVIA extra (banderas / capitales) ───────────────────────────────────
  String get triviaModeFlags => _t({
    'es': 'MODO BANDERAS', 'en': 'FLAGS MODE', 'fr': 'MODE DRAPEAUX',
    'it': 'MODALITÀ BANDIERE', 'de': 'FLAGGEN-MODUS',
  });
  String get triviaModeCapitals => _t({
    'es': 'MODO CAPITALES', 'en': 'CAPITALS MODE', 'fr': 'MODE CAPITALES',
    'it': 'MODALITÀ CAPITALI', 'de': 'HAUPTSTÄDTE-MODUS',
  });
  String get triviaChooseMode => _t({
    'es': 'Elige cómo quieres jugar',
    'en': 'Choose how you want to play',
    'fr': 'Choisissez comment jouer',
    'it': 'Scegli come vuoi giocare',
    'de': 'Wähle, wie du spielen möchtest',
  });
  String get triviaCampaign => _t({
    'es': 'Campaña', 'en': 'Campaign', 'fr': 'Campagne',
    'it': 'Campagna', 'de': 'Kampagne',
  });
  String get triviaCampaignSub => _t({
    'es': '¿Podrás completarlo sin fallos?',
    'en': 'Can you complete it without mistakes?',
    'fr': 'Pouvez-vous le compléter sans fautes ?',
    'it': 'Riesci a completarlo senza errori?',
    'de': 'Kannst du es ohne Fehler abschließen?',
  });
  String get triviaSurvival => _t({
    'es': 'Supervivencia', 'en': 'Survival', 'fr': 'Survie',
    'it': 'Sopravvivenza', 'de': 'Überleben',
  });
  String get triviaSurvivalSub => _t({
    'es': 'No hay sitio para el error',
    'en': 'No room for mistakes',
    'fr': 'Pas de place pour l\'erreur',
    'it': 'Nessun margine di errore',
    'de': 'Kein Platz für Fehler',
  });
  String get triviaIdentifyFlag => _t({
    'es': 'IDENTIFICA LA BANDERA', 'en': 'IDENTIFY THE FLAG',
    'fr': 'IDENTIFIE LE DRAPEAU', 'it': 'IDENTIFICA LA BANDIERA',
    'de': 'FLAGGE ERKENNEN',
  });
  String get triviaIdentifyCountry => _t({
    'es': 'IDENTIFICA EL PAÍS', 'en': 'IDENTIFY THE COUNTRY',
    'fr': 'IDENTIFIE LE PAYS', 'it': 'IDENTIFICA IL PAESE',
    'de': 'LAND ERKENNEN',
  });
  String get triviaColorHintFree => _t({
    'es': 'Ver color', 'en': 'Show color', 'fr': 'Voir couleur',
    'it': 'Vedi colore', 'de': 'Farbe zeigen',
  });
  String get triviaColorHintCost => _t({
    'es': 'Color −3s', 'en': 'Color −3s', 'fr': 'Couleur −3s',
    'it': 'Colore −3s', 'de': 'Farbe −3s',
  });
  String get triviaFlagColor => _t({
    'es': 'Color de la bandera', 'en': 'Flag color',
    'fr': 'Couleur du drapeau', 'it': 'Colore della bandiera',
    'de': 'Flaggenfarbe',
  });
  String get triviaConsecutive => _t({
    'es': 'aciertos consecutivos',
    'en': 'consecutive correct answers',
    'fr': 'bonnes réponses consécutives',
    'it': 'risposte consecutive corrette',
    'de': 'aufeinanderfolgende richtige Antworten',
  });
  String get triviaAccuracy => _t({
    'es': 'Precisión', 'en': 'Accuracy', 'fr': 'Précision',
    'it': 'Precisione', 'de': 'Genauigkeit',
  });
  String get triviaCorrectAnswers => _t({
    'es': 'Correctas', 'en': 'Correct', 'fr': 'Correctes',
    'it': 'Corrette', 'de': 'Richtig',
  });
  String get triviaWrongAnswers => _t({
    'es': 'Falladas', 'en': 'Wrong', 'fr': 'Ratées',
    'it': 'Sbagliate', 'de': 'Falsch',
  });
  String get triviaCountries => _t({
    'es': 'Países', 'en': 'Countries', 'fr': 'Pays',
    'it': 'Paesi', 'de': 'Länder',
  });
  String get triviaPerfect => _t({
    'es': '¡PERFECTO!', 'en': 'PERFECT!', 'fr': 'PARFAIT !',
    'it': 'PERFETTO!', 'de': 'PERFEKT!',
  });
  String get triviaRoundComplete => _t({
    'es': '¡RONDA COMPLETADA!', 'en': 'ROUND COMPLETE!',
    'fr': 'TOUR TERMINÉ !', 'it': 'ROUND COMPLETATO!',
    'de': 'RUNDE ABGESCHLOSSEN!',
  });
  String triviaSeenAllCountries(int n) => _t({
    'es': 'Has visto los $n países',
    'en': 'You\'ve seen all $n countries',
    'fr': 'Vous avez vu les $n pays',
    'it': 'Hai visto tutti i $n paesi',
    'de': 'Du hast alle $n Länder gesehen',
  });
  String get triviaNoMistakes => _t({
    'es': '¡SIN FALLOS!', 'en': 'NO MISTAKES!', 'fr': 'SANS FAUTES !',
    'it': 'SENZA ERRORI!', 'de': 'KEINE FEHLER!',
  });
  String get triviaPlayAnotherRound => _t({
    'es': 'Jugar otra ronda', 'en': 'Play another round',
    'fr': 'Jouer un autre tour', 'it': 'Gioca un altro round',
    'de': 'Weitere Runde spielen',
  });
  String get triviaGoHome => _t({
    'es': 'Ir al inicio', 'en': 'Go home', 'fr': 'Aller à l\'accueil',
    'it': 'Vai alla home', 'de': 'Zur Startseite',
  });

  /// Traduce un nombre de color desde su forma en español (clave interna)
  /// al idioma activo. Usado por la pista de color en el modo capitales.
  String colorName(String esName) {
    const keys = [
      'Rojo', 'Amarillo', 'Verde', 'Azul', 'Blanco',
      'Negro', 'Naranja', 'Morado', 'Dorado', 'Gris',
    ];
    final vals = _t({
      'es': 'Rojo,Amarillo,Verde,Azul,Blanco,Negro,Naranja,Morado,Dorado,Gris',
      'en': 'Red,Yellow,Green,Blue,White,Black,Orange,Purple,Gold,Gray',
      'fr': 'Rouge,Jaune,Vert,Bleu,Blanc,Noir,Orange,Violet,Doré,Gris',
      'it': 'Rosso,Giallo,Verde,Blu,Bianco,Nero,Arancione,Viola,Dorato,Grigio',
      'de': 'Rot,Gelb,Grün,Blau,Weiß,Schwarz,Orange,Lila,Gold,Grau',
    }).split(',');
    final i = keys.indexOf(esName);
    return i >= 0 ? vals[i] : esName;
  }

  // ══════════════════════════════════════════════════════════════════════════
  // WORLDLE
  // ══════════════════════════════════════════════════════════════════════════
  String get worldleGuess => _t({
    'es': 'Escribe un país...', 'en': 'Type a country...',
    'fr': 'Tapez un pays...', 'it': 'Digita un paese...',
    'de': 'Land eingeben...',
  });
  String get worldleCorrect => _t({
    'es': '¡CORRECTO!', 'en': 'CORRECT!', 'fr': 'CORRECT !',
    'it': 'CORRETTO!', 'de': 'RICHTIG!',
  });
  String get worldleGameOver => _t({
    'es': '¡GAME OVER!', 'en': 'GAME OVER!', 'fr': 'PARTIE TERMINÉE !',
    'it': 'GAME OVER!', 'de': 'SPIEL VORBEI!',
  });
  String get worldleItWas => _t({
    'es': 'Era este país:', 'en': 'It was this country:',
    'fr': 'C\'était ce pays :', 'it': 'Era questo paese:',
    'de': 'Es war dieses Land:',
  });
  String get worldleAttempts => _t({
    'es': 'intentos', 'en': 'attempts', 'fr': 'tentatives',
    'it': 'tentativi', 'de': 'Versuche',
  });
  String get worldleNew => _t({
    'es': 'Nuevo', 'en': 'New', 'fr': 'Nouveau',
    'it': 'Nuovo', 'de': 'Neu',
  });
  // Columnas Worldle
  String get colContinent => _t({
    'es': 'Cont.', 'en': 'Cont.', 'fr': 'Cont.',
    'it': 'Cont.', 'de': 'Kont.',
  });
  String get colFlag => _t({
    'es': 'Bandera', 'en': 'Flag', 'fr': 'Drapeau',
    'it': 'Bandiera', 'de': 'Flagge',
  });
  String get colPopulation => _t({
    'es': 'Pobla.', 'en': 'Pop.', 'fr': 'Pop.',
    'it': 'Pop.', 'de': 'Bev.',
  });
  String get colCoast => _t({
    'es': 'Costa', 'en': 'Coast', 'fr': 'Côte',
    'it': 'Costa', 'de': 'Küste',
  });
  String get colPosition => _t({
    'es': 'Posición', 'en': 'Position', 'fr': 'Position',
    'it': 'Posizione', 'de': 'Position',
  });
  String get colCurrency => _t({
    'es': 'Moneda', 'en': 'Currency', 'fr': 'Monnaie',
    'it': 'Valuta', 'de': 'Währung',
  });
  String get colLanguage => _t({
    'es': 'Idioma', 'en': 'Language', 'fr': 'Langue',
    'it': 'Lingua', 'de': 'Sprache',
  });

  // ══════════════════════════════════════════════════════════════════════════
  // WORLD MARKET
  // ══════════════════════════════════════════════════════════════════════════
  String get wmQuestion => _t({
    'es': '¿Cuál tiene más habitantes?',
    'en': 'Which has more inhabitants?',
    'fr': 'Lequel a le plus d\'habitants ?',
    'it': 'Quale ha più abitanti?',
    'de': 'Welches hat mehr Einwohner?',
  });
  String get wmStreak => _t({
    'es': 'Racha', 'en': 'Streak', 'fr': 'Série',
    'it': 'Serie', 'de': 'Serie',
  });

  // ══════════════════════════════════════════════════════════════════════════
  // TIENDA
  // ══════════════════════════════════════════════════════════════════════════
  String get shopTitle => _t({
    'es': 'Tienda', 'en': 'Shop', 'fr': 'Boutique',
    'it': 'Negozio', 'de': 'Shop',
  });
  String get shopCoins => _t({
    'es': 'monedas', 'en': 'coins', 'fr': 'pièces',
    'it': 'monete', 'de': 'Münzen',
  });
  String get shopCoinsLabel => _t({
    'es': 'monedas', 'en': 'coins', 'fr': 'pièces',
    'it': 'monete', 'de': 'Münzen',
  });
  String get shopCoinsHint => _t({
    'es': 'Completa niveles con estrellas para ganar más',
    'en': 'Complete levels with stars to earn more',
    'fr': 'Terminez des niveaux avec des étoiles pour en gagner plus',
    'it': 'Completa livelli con stelle per guadagnarne di più',
    'de': 'Schließe Level mit Sternen ab um mehr zu verdienen',
  });
  String get shopItems => _t({
    'es': 'Objetos', 'en': 'Items', 'fr': 'Objets',
    'it': 'Oggetti', 'de': 'Gegenstände',
  });
  String get shopOwned => _t({
    'es': 'Tienes', 'en': 'Owned', 'fr': 'Possédé',
    'it': 'Posseduti', 'de': 'Besitzt',
  });
  String get shopBuy => _t({
    'es': 'Comprar', 'en': 'Buy', 'fr': 'Acheter',
    'it': 'Acquista', 'de': 'Kaufen',
  });
  String get shopBuying => _t({
    'es': 'Comprando...', 'en': 'Buying...', 'fr': 'Achat...',
    'it': 'Acquisto...', 'de': 'Kaufe...',
  });
  String get shopNoCoins => _t({
    'es': 'Monedas insuficientes', 'en': 'Not enough coins',
    'fr': 'Pièces insuffisantes', 'it': 'Monete insufficienti',
    'de': 'Nicht genug Münzen',
  });
  String get shopNotEnoughCoins => _t({
    'es': 'No tienes suficientes monedas 😕',
    'en': 'Not enough coins 😕',
    'fr': 'Pas assez de pièces 😕',
    'it': 'Monete insufficienti 😕',
    'de': 'Nicht genug Münzen 😕',
  });
  String get shopMagnifierObtained => _t({
    'es': '¡Lupa obtenida! 🔍', 'en': 'Magnifier obtained! 🔍',
    'fr': 'Loupe obtenue ! 🔍', 'it': 'Lente ottenuta! 🔍',
    'de': 'Lupe erhalten! 🔍',
  });
  String get shopMagnifierName => _t({
    'es': 'Lupa Mágica', 'en': 'Magic Magnifier',
    'fr': 'Loupe Magique', 'it': 'Lente Magica',
    'de': 'Magische Lupe',
  });
  String get shopMagnifierDesc => _t({
    'es': 'Coloca automáticamente una pieza en su posición correcta. '
          'También obtienes 1 lupa al subir de nivel de jugador.',
    'en': 'Automatically places a piece in its correct position. '
          'You also get 1 magnifier when leveling up.',
    'fr': 'Place automatiquement une pièce à sa bonne position. '
          'Vous obtenez aussi 1 loupe en montant de niveau.',
    'it': 'Posiziona automaticamente un pezzo nella posizione corretta. '
          'Ottieni anche 1 lente salendo di livello.',
    'de': 'Platziert automatisch ein Teil an der richtigen Position. '
          'Du erhältst auch 1 Lupe beim Levelaufstieg.',
  });
  String get shopComingSoon => _t({
    'es': 'Próximamente', 'en': 'Coming soon',
    'fr': 'Bientôt disponible', 'it': 'Prossimamente',
    'de': 'Demnächst',
  });
  String get shopTimeName => _t({
    'es': 'Tiempo Extra', 'en': 'Extra Time',
    'fr': 'Temps Supplémentaire', 'it': 'Tempo Extra',
    'de': 'Extrazeit',
  });
  String get shopTimeDesc => _t({
    'es': 'Próximamente — añade 60 segundos al cronómetro.',
    'en': 'Coming soon — adds 60 seconds to the timer.',
    'fr': 'Bientôt — ajoute 60 secondes au chronomètre.',
    'it': 'Prossimamente — aggiunge 60 secondi al timer.',
    'de': 'Demnächst — fügt 60 Sekunden zum Timer hinzu.',
  });
  String get shopHintName => _t({
    'es': 'Pista', 'en': 'Hint', 'fr': 'Indice',
    'it': 'Suggerimento', 'de': 'Hinweis',
  });
  String get shopHintDesc => _t({
    'es': 'Próximamente — resalta la posición correcta de 3 piezas.',
    'en': 'Coming soon — highlights the correct position of 3 pieces.',
    'fr': 'Bientôt — met en évidence la position de 3 pièces.',
    'it': 'Prossimamente — evidenzia la posizione corretta di 3 pezzi.',
    'de': 'Demnächst — hebt die richtige Position von 3 Teilen hervor.',
  });
  String get shopShuffleName => _t({
    'es': 'Recolocar', 'en': 'Reshuffle', 'fr': 'Redistribuer',
    'it': 'Riposiziona', 'de': 'Neu mischen',
  });
  String get shopShuffleDesc => _t({
    'es': 'Próximamente — redistribuye aleatoriamente las piezas.',
    'en': 'Coming soon — randomly redistributes the pieces.',
    'fr': 'Bientôt — redistribue les pièces aléatoirement.',
    'it': 'Prossimamente — ridistribuisce casualmente i pezzi.',
    'de': 'Demnächst — verteilt die Teile zufällig neu.',
  });

  // ══════════════════════════════════════════════════════════════════════════
  // RANKINGS / AMIGOS
  // ══════════════════════════════════════════════════════════════════════════
  String get rankings => _t({
    'es': 'Rankings', 'en': 'Rankings', 'fr': 'Classements',
    'it': 'Classifiche', 'de': 'Ranglisten',
  });
  String get friends => _t({
    'es': 'Amigos', 'en': 'Friends', 'fr': 'Amis',
    'it': 'Amici', 'de': 'Freunde',
  });
  String get globalRanking => _t({
    'es': 'Global', 'en': 'Global', 'fr': 'Mondial',
    'it': 'Globale', 'de': 'Global',
  });
  String get rankAnimals => _t({
    'es': 'Animales', 'en': 'Animals', 'fr': 'Animaux',
    'it': 'Animali', 'de': 'Tiere',
  });
  String get rankNobody => _t({
    'es': 'Nadie en el ranking todavía',
    'en': 'Nobody in the ranking yet',
    'fr': 'Personne dans le classement pour l\'instant',
    'it': 'Nessuno nella classifica ancora',
    'de': 'Noch niemand in der Rangliste',
  });
  String get rankBeFirst => _t({
    'es': '¡Sé el primero!', 'en': 'Be the first!',
    'fr': 'Soyez le premier !', 'it': 'Sii il primo!',
    'de': 'Sei der Erste!',
  });
  String get rankUnknown => _t({
    'es': 'Desconocido', 'en': 'Unknown', 'fr': 'Inconnu',
    'it': 'Sconosciuto', 'de': 'Unbekannt',
  });

  // ══════════════════════════════════════════════════════════════════════════
  // AMIGOS
  // ══════════════════════════════════════════════════════════════════════════
  String get friendsMy => _t({
    'es': 'Mis amigos', 'en': 'My friends', 'fr': 'Mes amis',
    'it': 'I miei amici', 'de': 'Meine Freunde',
  });
  String get friendsSearch => _t({
    'es': 'Buscar', 'en': 'Search', 'fr': 'Rechercher',
    'it': 'Cerca', 'de': 'Suchen',
  });
  String get friendsSearchHint => _t({
    'es': 'Buscar por nombre de usuario...',
    'en': 'Search by username...',
    'fr': 'Rechercher par nom d\'utilisateur...',
    'it': 'Cerca per nome utente...',
    'de': 'Nach Benutzername suchen...',
  });
  String get friendsRequestsReceived => _t({
    'es': 'Solicitudes recibidas', 'en': 'Received requests',
    'fr': 'Demandes reçues', 'it': 'Richieste ricevute',
    'de': 'Erhaltene Anfragen',
  });
  String get friendsRequestsSent => _t({
    'es': 'Solicitudes enviadas', 'en': 'Sent requests',
    'fr': 'Demandes envoyées', 'it': 'Richieste inviate',
    'de': 'Gesendete Anfragen',
  });
  String get friendsEmpty => _t({
    'es': 'Aún no tienes amigos', 'en': 'You have no friends yet',
    'fr': 'Vous n\'avez pas encore d\'amis',
    'it': 'Non hai ancora amici',
    'de': 'Du hast noch keine Freunde',
  });
  String get friendsEmptySub => _t({
    'es': 'Ve a "Buscar" para encontrar\na otros jugadores',
    'en': 'Go to "Search" to find\nother players',
    'fr': 'Allez dans "Rechercher" pour trouver\nd\'autres joueurs',
    'it': 'Vai a "Cerca" per trovare\naltri giocatori',
    'de': 'Gehe zu "Suchen" um\nandere Spieler zu finden',
  });
  String get friendsSearchBtn => _t({
    'es': 'Buscar jugadores', 'en': 'Search players',
    'fr': 'Rechercher des joueurs', 'it': 'Cerca giocatori',
    'de': 'Spieler suchen',
  });
  String get friendsSearchTip => _t({
    'es': 'Escribe al menos 2 letras\npara buscar jugadores',
    'en': 'Type at least 2 letters\nto search players',
    'fr': 'Tapez au moins 2 lettres\npour chercher des joueurs',
    'it': 'Digita almeno 2 lettere\nper cercare giocatori',
    'de': 'Mindestens 2 Buchstaben\num Spieler zu suchen',
  });
  String get friendsNotFound => _t({
    'es': 'No se encontró', 'en': 'Not found',
    'fr': 'Introuvable', 'it': 'Non trovato',
    'de': 'Nicht gefunden',
  });
  String get friendsNotFoundSub => _t({
    'es': 'Prueba con otro nombre de usuario',
    'en': 'Try a different username',
    'fr': 'Essayez un autre nom d\'utilisateur',
    'it': 'Prova con un altro nome utente',
    'de': 'Versuche einen anderen Benutzernamen',
  });
  String get friendRequestSent => _t({
    'es': 'Solicitud enviada ✓', 'en': 'Request sent ✓',
    'fr': 'Demande envoyée ✓', 'it': 'Richiesta inviata ✓',
    'de': 'Anfrage gesendet ✓',
  });
  String get friendRequestCancelled => _t({
    'es': 'Solicitud cancelada', 'en': 'Request cancelled',
    'fr': 'Demande annulée', 'it': 'Richiesta annullata',
    'de': 'Anfrage abgebrochen',
  });
  String get friendAdded => _t({
    'es': '¡Ahora sois amigos! 🎉', 'en': 'You are now friends! 🎉',
    'fr': 'Vous êtes maintenant amis ! 🎉',
    'it': 'Ora siete amici! 🎉',
    'de': 'Ihr seid jetzt Freunde! 🎉',
  });
  String get friendRequestRejected => _t({
    'es': 'Solicitud rechazada', 'en': 'Request rejected',
    'fr': 'Demande refusée', 'it': 'Richiesta rifiutata',
    'de': 'Anfrage abgelehnt',
  });
  String get friendRemoved => _t({
    'es': 'Amigo eliminado', 'en': 'Friend removed',
    'fr': 'Ami supprimé', 'it': 'Amico rimosso',
    'de': 'Freund entfernt',
  });
  String get friendRemoveTitle => _t({
    'es': 'Eliminar amigo', 'en': 'Remove friend',
    'fr': 'Supprimer ami', 'it': 'Rimuovi amico',
    'de': 'Freund entfernen',
  });
  String get friendRemoveConfirm => _t({
    'es': '¿Seguro que quieres eliminar este amigo?',
    'en': 'Are you sure you want to remove this friend?',
    'fr': 'Voulez-vous vraiment supprimer cet ami ?',
    'it': 'Sei sicuro di voler rimuovere questo amico?',
    'de': 'Bist du sicher, dass du diesen Freund entfernen möchtest?',
  });
  String get friendRemoveBtn => _t({
    'es': 'Eliminar', 'en': 'Remove', 'fr': 'Supprimer',
    'it': 'Rimuovi', 'de': 'Entfernen',
  });
  String get friendStarsTotal => _t({
    'es': 'estrellas totales', 'en': 'total stars',
    'fr': 'étoiles au total', 'it': 'stelle totali',
    'de': 'Sterne gesamt',
  });
  String get friendStars => _t({
    'es': 'estrellas', 'en': 'stars', 'fr': 'étoiles',
    'it': 'stelle', 'de': 'Sterne',
  });
  String get friendMessage => _t({
    'es': 'Mensaje', 'en': 'Message', 'fr': 'Message',
    'it': 'Messaggio', 'de': 'Nachricht',
  });
  String get friendChallenge => _t({
    'es': 'Desafiar', 'en': 'Challenge', 'fr': 'Défier',
    'it': 'Sfida', 'de': 'Herausfordern',
  });
  String get friendChallengeTo => _t({
    'es': 'Desafiar a', 'en': 'Challenge', 'fr': 'Défier',
    'it': 'Sfida', 'de': 'Herausfordern',
  });
  String get friendChooseMode => _t({
    'es': 'Elige el modo del duelo', 'en': 'Choose duel mode',
    'fr': 'Choisissez le mode du duel', 'it': 'Scegli la modalità duello',
    'de': 'Duellmodus wählen',
  });
  String get friendAlreadyFriend => _t({
    'es': 'Amigos', 'en': 'Friends', 'fr': 'Amis',
    'it': 'Amici', 'de': 'Freunde',
  });
  String get friendAdd => _t({
    'es': 'Añadir', 'en': 'Add', 'fr': 'Ajouter',
    'it': 'Aggiungi', 'de': 'Hinzufügen',
  });
  String get friendAccept => _t({
    'es': '¡Aceptar!', 'en': 'Accept!', 'fr': 'Accepter !',
    'it': 'Accetta!', 'de': 'Annehmen!',
  });
  String get friendRequestSentLabel => _t({
    'es': 'Solicitud enviada · pendiente',
    'en': 'Request sent · pending',
    'fr': 'Demande envoyée · en attente',
    'it': 'Richiesta inviata · in attesa',
    'de': 'Anfrage gesendet · ausstehend',
  });
  String get friendWantsToAdd => _t({
    'es': 'Quiere ser tu amigo', 'en': 'Wants to be your friend',
    'fr': 'Veut être votre ami', 'it': 'Vuole essere tuo amico',
    'de': 'Möchte dein Freund sein',
  });
  String get duelChallengesYouIn => _t({
    'es': 'te reta en', 'en': 'challenges you in',
    'fr': 'vous défie en', 'it': 'ti sfida in',
    'de': 'fordert dich heraus in',
  });

  // ══════════════════════════════════════════════════════════════════════════
  // CHAT
  // ══════════════════════════════════════════════════════════════════════════
  String get chatOnline => _t({
    'es': 'En línea', 'en': 'Online', 'fr': 'En ligne',
    'it': 'Online', 'de': 'Online',
  });
  String get chatToday => _t({
    'es': 'Hoy', 'en': 'Today', 'fr': 'Aujourd\'hui',
    'it': 'Oggi', 'de': 'Heute',
  });
  String get chatYesterday => _t({
    'es': 'Ayer', 'en': 'Yesterday', 'fr': 'Hier',
    'it': 'Ieri', 'de': 'Gestern',
  });
  String get chatSayHello => _t({
    'es': '¡Di hola a', 'en': 'Say hi to', 'fr': 'Dis bonjour à',
    'it': 'Di\' ciao a', 'de': 'Sag Hallo zu',
  });
  String get chatBeFirst => _t({
    'es': 'Sé el primero en escribir 👋',
    'en': 'Be the first to write 👋',
    'fr': 'Soyez le premier à écrire 👋',
    'it': 'Sii il primo a scrivere 👋',
    'de': 'Sei der Erste, der schreibt 👋',
  });
  String get chatHint => _t({
    'es': 'Escribe un mensaje...', 'en': 'Write a message...',
    'fr': 'Écrivez un message...', 'it': 'Scrivi un messaggio...',
    'de': 'Nachricht schreiben...',
  });

  // ══════════════════════════════════════════════════════════════════════════
  // DUELO
  // ══════════════════════════════════════════════════════════════════════════
  String get duelTitle => _t({
    'es': 'DUELO', 'en': 'DUEL', 'fr': 'DUEL',
    'it': 'DUELLO', 'de': 'DUELL',
  });
  String get duelSentTo => _t({
    'es': 'Desafío enviado a', 'en': 'Challenge sent to',
    'fr': 'Défi envoyé à', 'it': 'Sfida inviata a',
    'de': 'Herausforderung gesendet an',
  });
  String get duelFrom => _t({
    'es': 'Desafío de', 'en': 'Challenge from',
    'fr': 'Défi de', 'it': 'Sfida da',
    'de': 'Herausforderung von',
  });
  String get duelMode => _t({
    'es': 'Modo', 'en': 'Mode', 'fr': 'Mode',
    'it': 'Modalità', 'de': 'Modus',
  });
  String get duelQuestions => _t({
    'es': 'preguntas', 'en': 'questions', 'fr': 'questions',
    'it': 'domande', 'de': 'Fragen',
  });
  String get duelWaiting => _t({
    'es': 'Esperando respuesta', 'en': 'Waiting for response',
    'fr': 'En attente de réponse', 'it': 'In attesa di risposta',
    'de': 'Warte auf Antwort',
  });
  String get duelPreparing => _t({
    'es': 'Preparando duelo', 'en': 'Preparing duel',
    'fr': 'Préparation du duel', 'it': 'Preparazione duello',
    'de': 'Duell wird vorbereitet',
  });
  String get duelCancelChallenge => _t({
    'es': 'Cancelar desafío', 'en': 'Cancel challenge',
    'fr': 'Annuler le défi', 'it': 'Annulla sfida',
    'de': 'Herausforderung abbrechen',
  });
  String get duelDecline => _t({
    'es': 'Rechazar', 'en': 'Decline', 'fr': 'Refuser',
    'it': 'Rifiuta', 'de': 'Ablehnen',
  });
  String get duelCancelled => _t({
    'es': 'El desafío fue rechazado o cancelado',
    'en': 'The challenge was declined or cancelled',
    'fr': 'Le défi a été refusé ou annulé',
    'it': 'La sfida è stata rifiutata o annullata',
    'de': 'Die Herausforderung wurde abgelehnt oder abgebrochen',
  });
  String get duelYou => _t({
    'es': 'Tú', 'en': 'You', 'fr': 'Toi',
    'it': 'Tu', 'de': 'Du',
  });
  String get duelPts => _t({
    'es': 'pts', 'en': 'pts', 'fr': 'pts',
    'it': 'pts', 'de': 'Pkt',
  });
  String get duelAlreadyAnswered => _t({
    'es': 'ya respondió', 'en': 'already answered',
    'fr': 'a déjà répondu', 'it': 'ha già risposto',
    'de': 'hat bereits geantwortet',
  });
  String get duelWaitingFor => _t({
    'es': 'Esperando a', 'en': 'Waiting for',
    'fr': 'En attente de', 'it': 'In attesa di',
    'de': 'Warten auf',
  });
  String get duelVictory => _t({
    'es': '¡VICTORIA!', 'en': 'VICTORY!', 'fr': 'VICTOIRE !',
    'it': 'VITTORIA!', 'de': 'SIEG!',
  });
  String get duelDefeat => _t({
    'es': '¡DERROTA!', 'en': 'DEFEAT!', 'fr': 'DÉFAITE !',
    'it': 'SCONFITTA!', 'de': 'NIEDERLAGE!',
  });
  String get duelTie => _t({
    'es': '¡EMPATE!', 'en': 'TIE!', 'fr': 'ÉGALITÉ !',
    'it': 'PAREGGIO!', 'de': 'UNENTSCHIEDEN!',
  });
  String get duelVictorySub => _t({
    'es': '¡Lo hiciste genial!', 'en': 'You did great!',
    'fr': 'Tu t\'en es bien sorti !', 'it': 'Hai fatto un ottimo lavoro!',
    'de': 'Du hast es toll gemacht!',
  });
  String get duelDefeatSub => _t({
    'es': 'Mejor suerte la próxima', 'en': 'Better luck next time',
    'fr': 'Meilleure chance la prochaine fois',
    'it': 'Meglio fortuna la prossima volta',
    'de': 'Viel Glück beim nächsten Mal',
  });
  String get duelTieSub => _t({
    'es': 'Ninguno gana', 'en': 'Nobody wins',
    'fr': 'Personne ne gagne', 'it': 'Nessuno vince',
    'de': 'Niemand gewinnt',
  });
  String get duelHome => _t({
    'es': 'Inicio', 'en': 'Home', 'fr': 'Accueil',
    'it': 'Home', 'de': 'Start',
  });

  // ══════════════════════════════════════════════════════════════════════════
  // NOMBRES DE PAÍSES (para WorldData y Worldle)
  // ══════════════════════════════════════════════════════════════════════════
  Map<String, String> get countryNames => _countryNamesMap[languageCode]
      ?? _countryNamesMap['es']!;

  String countryName(String spanishName) =>
      countryNames[spanishName] ?? spanishName;

  static const Map<String, Map<String, String>> _countryNamesMap = {
    'es': {},
    'en': {
      'España': 'Spain', 'Francia': 'France', 'Alemania': 'Germany',
      'Italia': 'Italy', 'Portugal': 'Portugal', 'Reino Unido': 'United Kingdom',
      'Países Bajos': 'Netherlands', 'Bélgica': 'Belgium', 'Suiza': 'Switzerland',
      'Austria': 'Austria', 'Suecia': 'Sweden', 'Noruega': 'Norway',
      'Dinamarca': 'Denmark', 'Finlandia': 'Finland', 'Polonia': 'Poland',
      'República Checa': 'Czech Republic', 'Hungría': 'Hungary', 'Rumanía': 'Romania',
      'Bulgaria': 'Bulgaria', 'Grecia': 'Greece', 'Turquía': 'Turkey',
      'Rusia': 'Russia', 'Ucrania': 'Ukraine', 'Croacia': 'Croatia',
      'Serbia': 'Serbia', 'Eslovaquia': 'Slovakia', 'Eslovenia': 'Slovenia',
      'Albania': 'Albania', 'Estonia': 'Estonia', 'Letonia': 'Latvia',
      'Lituania': 'Lithuania', 'Irlanda': 'Ireland', 'Islandia': 'Iceland',
      'Luxemburgo': 'Luxembourg', 'Malta': 'Malta', 'Moldavia': 'Moldova',
      'Bielorrusia': 'Belarus', 'Georgia': 'Georgia', 'Armenia': 'Armenia',
      'Azerbaiyán': 'Azerbaijan', 'Macedonia del Norte': 'North Macedonia',
      'Bosnia-Herzegovina': 'Bosnia and Herzegovina', 'Montenegro': 'Montenegro',
      'Kosovo': 'Kosovo', 'Chipre': 'Cyprus', 'Andorra': 'Andorra',
      'Mónaco': 'Monaco', 'Liechtenstein': 'Liechtenstein',
      'San Marino': 'San Marino', 'Ciudad del Vaticano': 'Vatican City',
      'Estados Unidos': 'United States', 'Canadá': 'Canada', 'México': 'Mexico',
      'Cuba': 'Cuba', 'Jamaica': 'Jamaica', 'Guatemala': 'Guatemala',
      'Honduras': 'Honduras', 'El Salvador': 'El Salvador', 'Nicaragua': 'Nicaragua',
      'Costa Rica': 'Costa Rica', 'Panamá': 'Panama',
      'República Dominicana': 'Dominican Republic', 'Haití': 'Haiti',
      'Trinidad y Tobago': 'Trinidad and Tobago', 'Bahamas': 'Bahamas',
      'Belice': 'Belize', 'Barbados': 'Barbados', 'Granada': 'Grenada',
      'Dominica': 'Dominica', 'Antigua y Barbuda': 'Antigua and Barbuda',
      'Santa Lucía': 'Saint Lucia',
      'San Vicente y las Granadinas': 'Saint Vincent and the Grenadines',
      'San Cristóbal y Nieves': 'Saint Kitts and Nevis',
      'Brasil': 'Brazil', 'Argentina': 'Argentina', 'Chile': 'Chile',
      'Colombia': 'Colombia', 'Venezuela': 'Venezuela', 'Perú': 'Peru',
      'Ecuador': 'Ecuador', 'Bolivia': 'Bolivia', 'Paraguay': 'Paraguay',
      'Uruguay': 'Uruguay', 'Guyana': 'Guyana', 'Surinam': 'Suriname',
      'Marruecos': 'Morocco', 'Argelia': 'Algeria', 'Túnez': 'Tunisia',
      'Libia': 'Libya', 'Egipto': 'Egypt', 'Etiopía': 'Ethiopia',
      'Kenia': 'Kenya', 'Tanzania': 'Tanzania', 'Uganda': 'Uganda',
      'Sudán': 'Sudan', 'Somalia': 'Somalia', 'Eritrea': 'Eritrea',
      'Nigeria': 'Nigeria', 'Ghana': 'Ghana', 'Senegal': 'Senegal',
      'Camerún': 'Cameroon', 'Costa de Marfil': 'Ivory Coast',
      'Mali': 'Mali', 'Níger': 'Niger', 'Guinea': 'Guinea',
      'Congo (Rep. Dem.)': 'DR Congo', 'Congo (Rep.)': 'Republic of Congo',
      'Angola': 'Angola', 'Mozambique': 'Mozambique', 'Zimbabue': 'Zimbabwe',
      'Zambia': 'Zambia', 'Burkina Faso': 'Burkina Faso', 'Chad': 'Chad',
      'Ruanda': 'Rwanda', 'Benín': 'Benin', 'Togo': 'Togo',
      'Sierra Leona': 'Sierra Leone', 'Liberia': 'Liberia', 'Gabón': 'Gabon',
      'Mauritania': 'Mauritania', 'Guinea Ecuatorial': 'Equatorial Guinea',
      'República Centroafricana': 'Central African Republic',
      'Guinea-Bisáu': 'Guinea-Bissau', 'Gambia': 'Gambia',
      'Cabo Verde': 'Cape Verde', 'Santo Tomé y Príncipe': 'São Tomé and Príncipe',
      'Comoras': 'Comoros', 'Sudáfrica': 'South Africa', 'Botsuana': 'Botswana',
      'Namibia': 'Namibia', 'Malaui': 'Malawi', 'Madagascar': 'Madagascar',
      'Lesoto': 'Lesotho', 'Suazilandia': 'Eswatini', 'Mauricio': 'Mauritius',
      'Seychelles': 'Seychelles', 'Sudán del Sur': 'South Sudan',
      'Yibuti': 'Djibouti',
      'Arabia Saudí': 'Saudi Arabia', 'Irán': 'Iran', 'Irak': 'Iraq',
      'Israel': 'Israel', 'Jordania': 'Jordan', 'Siria': 'Syria',
      'Líbano': 'Lebanon', 'Yemen': 'Yemen', 'Omán': 'Oman',
      'Emiratos Árabes': 'UAE', 'Kuwait': 'Kuwait', 'Qatar': 'Qatar',
      'Baréin': 'Bahrain', 'Palestina': 'Palestine',
      'India': 'India', 'Pakistán': 'Pakistan', 'Bangladés': 'Bangladesh',
      'Afganistán': 'Afghanistan', 'Kazajistán': 'Kazakhstan',
      'Uzbekistán': 'Uzbekistan', 'Nepal': 'Nepal', 'Sri Lanka': 'Sri Lanka',
      'Maldivas': 'Maldives', 'Tayikistán': 'Tajikistan',
      'Kirguistán': 'Kyrgyzstan', 'Turkmenistán': 'Turkmenistan',
      'Bután': 'Bhutan', 'China': 'China', 'Japón': 'Japan',
      'Corea del Sur': 'South Korea', 'Corea del Norte': 'North Korea',
      'Mongolia': 'Mongolia', 'Vietnam': 'Vietnam', 'Tailandia': 'Thailand',
      'Indonesia': 'Indonesia', 'Filipinas': 'Philippines', 'Malasia': 'Malaysia',
      'Singapur': 'Singapore', 'Myanmar': 'Myanmar', 'Camboya': 'Cambodia',
      'Laos': 'Laos', 'Taiwán': 'Taiwan', 'Timor Oriental': 'East Timor',
      'Brunéi': 'Brunei', 'Australia': 'Australia', 'Nueva Zelanda': 'New Zealand',
      'Fiyi': 'Fiji', 'Papúa Nueva Guinea': 'Papua New Guinea',
      'Vanuatu': 'Vanuatu', 'Samoa': 'Samoa', 'Kiribati': 'Kiribati',
      'Tonga': 'Tonga', 'Micronesia': 'Micronesia', 'Palau': 'Palau',
      'Islas Marshall': 'Marshall Islands', 'Islas Salomón': 'Solomon Islands',
      'Nauru': 'Nauru', 'Tuvalu': 'Tuvalu',
    },
    'fr': {
      'España': 'Espagne', 'Francia': 'France', 'Alemania': 'Allemagne',
      'Italia': 'Italie', 'Portugal': 'Portugal', 'Reino Unido': 'Royaume-Uni',
      'Países Bajos': 'Pays-Bas', 'Bélgica': 'Belgique', 'Suiza': 'Suisse',
      'Austria': 'Autriche', 'Suecia': 'Suède', 'Noruega': 'Norvège',
      'Dinamarca': 'Danemark', 'Finlandia': 'Finlande', 'Polonia': 'Pologne',
      'República Checa': 'République tchèque', 'Hungría': 'Hongrie',
      'Rumanía': 'Roumanie', 'Bulgaria': 'Bulgarie', 'Grecia': 'Grèce',
      'Turquía': 'Turquie', 'Rusia': 'Russie', 'Ucrania': 'Ukraine',
      'Croacia': 'Croatie', 'Serbia': 'Serbie', 'Eslovaquia': 'Slovaquie',
      'Eslovenia': 'Slovénie', 'Albania': 'Albanie', 'Estonia': 'Estonie',
      'Letonia': 'Lettonie', 'Lituania': 'Lituanie', 'Irlanda': 'Irlande',
      'Islandia': 'Islande', 'Luxemburgo': 'Luxembourg', 'Malta': 'Malte',
      'Moldavia': 'Moldavie', 'Bielorrusia': 'Biélorussie', 'Georgia': 'Géorgie',
      'Armenia': 'Arménie', 'Azerbaiyán': 'Azerbaïdjan',
      'Macedonia del Norte': 'Macédoine du Nord',
      'Bosnia-Herzegovina': 'Bosnie-Herzégovine', 'Montenegro': 'Monténégro',
      'Kosovo': 'Kosovo', 'Chipre': 'Chypre', 'Andorra': 'Andorre',
      'Mónaco': 'Monaco', 'Liechtenstein': 'Liechtenstein',
      'San Marino': 'Saint-Marin', 'Ciudad del Vaticano': 'Vatican',
      'Estados Unidos': 'États-Unis', 'Canadá': 'Canada', 'México': 'Mexique',
      'Cuba': 'Cuba', 'Jamaica': 'Jamaïque', 'Guatemala': 'Guatemala',
      'Honduras': 'Honduras', 'El Salvador': 'El Salvador',
      'Nicaragua': 'Nicaragua', 'Costa Rica': 'Costa Rica', 'Panamá': 'Panama',
      'República Dominicana': 'République dominicaine', 'Haití': 'Haïti',
      'Trinidad y Tobago': 'Trinité-et-Tobago', 'Bahamas': 'Bahamas',
      'Brasil': 'Brésil', 'Argentina': 'Argentine', 'Chile': 'Chili',
      'Colombia': 'Colombie', 'Venezuela': 'Venezuela', 'Perú': 'Pérou',
      'Ecuador': 'Équateur', 'Bolivia': 'Bolivie', 'Paraguay': 'Paraguay',
      'Uruguay': 'Uruguay', 'Guyana': 'Guyana', 'Surinam': 'Suriname',
      'Marruecos': 'Maroc', 'Argelia': 'Algérie', 'Túnez': 'Tunisie',
      'Libia': 'Libye', 'Egipto': 'Égypte', 'Etiopía': 'Éthiopie',
      'Kenia': 'Kenya', 'Tanzania': 'Tanzanie', 'Uganda': 'Ouganda',
      'Sudán': 'Soudan', 'Somalia': 'Somalie', 'Eritrea': 'Érythrée',
      'Nigeria': 'Nigeria', 'Ghana': 'Ghana', 'Senegal': 'Sénégal',
      'Camerún': 'Cameroun', 'Costa de Marfil': 'Côte d\'Ivoire',
      'Mali': 'Mali', 'Níger': 'Niger', 'Guinea': 'Guinée',
      'Congo (Rep. Dem.)': 'RD Congo', 'Congo (Rep.)': 'République du Congo',
      'Angola': 'Angola', 'Mozambique': 'Mozambique', 'Zimbabue': 'Zimbabwe',
      'Zambia': 'Zambie', 'Sudáfrica': 'Afrique du Sud', 'Botsuana': 'Botswana',
      'Namibia': 'Namibie', 'Malaui': 'Malawi', 'Madagascar': 'Madagascar',
      'Arabia Saudí': 'Arabie saoudite', 'Irán': 'Iran', 'Irak': 'Irak',
      'Israel': 'Israël', 'Jordania': 'Jordanie', 'Siria': 'Syrie',
      'Líbano': 'Liban', 'Yemen': 'Yémen', 'Omán': 'Oman',
      'Emiratos Árabes': 'Émirats arabes', 'Kuwait': 'Koweït',
      'Qatar': 'Qatar', 'Baréin': 'Bahreïn', 'Palestina': 'Palestine',
      'India': 'Inde', 'Pakistán': 'Pakistan', 'Bangladés': 'Bangladesh',
      'Afganistán': 'Afghanistan', 'Kazajistán': 'Kazakhstan',
      'Uzbekistán': 'Ouzbékistan', 'Nepal': 'Népal', 'Sri Lanka': 'Sri Lanka',
      'China': 'Chine', 'Japón': 'Japon', 'Corea del Sur': 'Corée du Sud',
      'Corea del Norte': 'Corée du Nord', 'Vietnam': 'Vietnam',
      'Tailandia': 'Thaïlande', 'Indonesia': 'Indonésie',
      'Filipinas': 'Philippines', 'Malasia': 'Malaisie',
      'Singapur': 'Singapour', 'Myanmar': 'Myanmar', 'Camboya': 'Cambodge',
      'Laos': 'Laos', 'Timor Oriental': 'Timor oriental',
      'Australia': 'Australie', 'Nueva Zelanda': 'Nouvelle-Zélande',
      'Fiyi': 'Fidji', 'Papúa Nueva Guinea': 'Papouasie-Nouvelle-Guinée',
    },
    'it': {
      'España': 'Spagna', 'Francia': 'Francia', 'Alemania': 'Germania',
      'Italia': 'Italia', 'Portugal': 'Portogallo', 'Reino Unido': 'Regno Unito',
      'Países Bajos': 'Paesi Bassi', 'Bélgica': 'Belgio', 'Suiza': 'Svizzera',
      'Austria': 'Austria', 'Suecia': 'Svezia', 'Noruega': 'Norvegia',
      'Dinamarca': 'Danimarca', 'Finlandia': 'Finlandia', 'Polonia': 'Polonia',
      'República Checa': 'Repubblica Ceca', 'Hungría': 'Ungheria',
      'Rumanía': 'Romania', 'Bulgaria': 'Bulgaria', 'Grecia': 'Grecia',
      'Turquía': 'Turchia', 'Rusia': 'Russia', 'Ucrania': 'Ucraina',
      'Croacia': 'Croazia', 'Serbia': 'Serbia', 'Eslovaquia': 'Slovacchia',
      'Eslovenia': 'Slovenia', 'Albania': 'Albania', 'Estonia': 'Estonia',
      'Letonia': 'Lettonia', 'Lituania': 'Lituania', 'Irlanda': 'Irlanda',
      'Islandia': 'Islanda', 'Luxemburgo': 'Lussemburgo', 'Malta': 'Malta',
      'Moldavia': 'Moldavia', 'Bielorrusia': 'Bielorussia',
      'Georgia': 'Georgia', 'Armenia': 'Armenia', 'Azerbaiyán': 'Azerbaigian',
      'Macedonia del Norte': 'Macedonia del Nord',
      'Bosnia-Herzegovina': 'Bosnia-Erzegovina', 'Montenegro': 'Montenegro',
      'Kosovo': 'Kosovo', 'Chipre': 'Cipro', 'Andorra': 'Andorra',
      'Mónaco': 'Monaco', 'San Marino': 'San Marino',
      'Ciudad del Vaticano': 'Città del Vaticano',
      'Estados Unidos': 'Stati Uniti', 'Canadá': 'Canada', 'México': 'Messico',
      'Cuba': 'Cuba', 'Jamaica': 'Giamaica', 'Guatemala': 'Guatemala',
      'Honduras': 'Honduras', 'Nicaragua': 'Nicaragua',
      'Costa Rica': 'Costa Rica', 'Panamá': 'Panama',
      'República Dominicana': 'Repubblica Dominicana', 'Haití': 'Haiti',
      'Trinidad y Tobago': 'Trinidad e Tobago', 'Bahamas': 'Bahamas',
      'Brasil': 'Brasile', 'Argentina': 'Argentina', 'Chile': 'Cile',
      'Colombia': 'Colombia', 'Venezuela': 'Venezuela', 'Perú': 'Perù',
      'Ecuador': 'Ecuador', 'Bolivia': 'Bolivia', 'Paraguay': 'Paraguay',
      'Uruguay': 'Uruguay', 'Guyana': 'Guyana', 'Surinam': 'Suriname',
      'Marruecos': 'Marocco', 'Argelia': 'Algeria', 'Túnez': 'Tunisia',
      'Libia': 'Libia', 'Egipto': 'Egitto', 'Etiopía': 'Etiopia',
      'Kenia': 'Kenya', 'Tanzania': 'Tanzania', 'Uganda': 'Uganda',
      'Sudán': 'Sudan', 'Somalia': 'Somalia', 'Eritrea': 'Eritrea',
      'Nigeria': 'Nigeria', 'Ghana': 'Ghana', 'Senegal': 'Senegal',
      'Camerún': 'Camerun', 'Costa de Marfil': 'Costa d\'Avorio',
      'Congo (Rep. Dem.)': 'Congo (Rep. Dem.)', 'Congo (Rep.)': 'Congo (Rep.)',
      'Angola': 'Angola', 'Mozambique': 'Mozambico', 'Zimbabue': 'Zimbabwe',
      'Zambia': 'Zambia', 'Sudáfrica': 'Sudafrica', 'Namibia': 'Namibia',
      'Malaui': 'Malawi', 'Madagascar': 'Madagascar',
      'Arabia Saudí': 'Arabia Saudita', 'Irán': 'Iran', 'Irak': 'Iraq',
      'Israel': 'Israele', 'Jordania': 'Giordania', 'Siria': 'Siria',
      'Líbano': 'Libano', 'Yemen': 'Yemen', 'Omán': 'Oman',
      'Emiratos Árabes': 'Emirati Arabi', 'Kuwait': 'Kuwait',
      'Qatar': 'Qatar', 'Baréin': 'Bahrain', 'Palestina': 'Palestina',
      'India': 'India', 'Pakistán': 'Pakistan', 'Bangladés': 'Bangladesh',
      'Afganistán': 'Afghanistan', 'Kazajistán': 'Kazakhstan',
      'Uzbekistán': 'Uzbekistan', 'Nepal': 'Nepal', 'Sri Lanka': 'Sri Lanka',
      'China': 'Cina', 'Japón': 'Giappone', 'Corea del Sur': 'Corea del Sud',
      'Corea del Norte': 'Corea del Nord', 'Vietnam': 'Vietnam',
      'Tailandia': 'Tailandia', 'Indonesia': 'Indonesia',
      'Filipinas': 'Filippine', 'Malasia': 'Malesia',
      'Singapur': 'Singapore', 'Myanmar': 'Myanmar', 'Camboya': 'Cambogia',
      'Australia': 'Australia', 'Nueva Zelanda': 'Nuova Zelanda',
      'Fiyi': 'Figi', 'Papúa Nueva Guinea': 'Papua Nuova Guinea',
    },
    'de': {
      'España': 'Spanien', 'Francia': 'Frankreich', 'Alemania': 'Deutschland',
      'Italia': 'Italien', 'Portugal': 'Portugal', 'Reino Unido': 'Vereinigtes Königreich',
      'Países Bajos': 'Niederlande', 'Bélgica': 'Belgien', 'Suiza': 'Schweiz',
      'Austria': 'Österreich', 'Suecia': 'Schweden', 'Noruega': 'Norwegen',
      'Dinamarca': 'Dänemark', 'Finlandia': 'Finnland', 'Polonia': 'Polen',
      'República Checa': 'Tschechien', 'Hungría': 'Ungarn',
      'Rumanía': 'Rumänien', 'Bulgaria': 'Bulgarien', 'Grecia': 'Griechenland',
      'Turquía': 'Türkei', 'Rusia': 'Russland', 'Ucrania': 'Ukraine',
      'Kroatien': 'Kroatien', 'Croacia': 'Kroatien', 'Serbia': 'Serbien',
      'Eslovaquia': 'Slowakei', 'Eslovenia': 'Slowenien', 'Albania': 'Albanien',
      'Estonia': 'Estland', 'Letonia': 'Lettland', 'Lituania': 'Litauen',
      'Irlanda': 'Irland', 'Islandia': 'Island', 'Luxemburgo': 'Luxemburg',
      'Malta': 'Malta', 'Moldavia': 'Moldawien', 'Bielorrusia': 'Weißrussland',
      'Georgia': 'Georgien', 'Armenia': 'Armenien', 'Azerbaiyán': 'Aserbaidschan',
      'Macedonia del Norte': 'Nordmazedonien',
      'Bosnia-Herzegovina': 'Bosnien und Herzegowina',
      'Montenegro': 'Montenegro', 'Kosovo': 'Kosovo', 'Chipre': 'Zypern',
      'Andorra': 'Andorra', 'Mónaco': 'Monaco', 'San Marino': 'San Marino',
      'Ciudad del Vaticano': 'Vatikanstadt',
      'Estados Unidos': 'Vereinigte Staaten', 'Canadá': 'Kanada',
      'México': 'Mexiko', 'Cuba': 'Kuba', 'Jamaica': 'Jamaika',
      'Guatemala': 'Guatemala', 'Honduras': 'Honduras',
      'Nicaragua': 'Nicaragua', 'Costa Rica': 'Costa Rica',
      'Panamá': 'Panama', 'República Dominicana': 'Dominikanische Republik',
      'Haití': 'Haiti', 'Trinidad y Tobago': 'Trinidad und Tobago',
      'Brasil': 'Brasilien', 'Argentina': 'Argentinien', 'Chile': 'Chile',
      'Colombia': 'Kolumbien', 'Venezuela': 'Venezuela', 'Perú': 'Peru',
      'Ecuador': 'Ecuador', 'Bolivia': 'Bolivien', 'Paraguay': 'Paraguay',
      'Uruguay': 'Uruguay', 'Guyana': 'Guyana', 'Surinam': 'Surinam',
      'Marruecos': 'Marokko', 'Argelia': 'Algerien', 'Túnez': 'Tunesien',
      'Libia': 'Libyen', 'Egipto': 'Ägypten', 'Etiopía': 'Äthiopien',
      'Kenia': 'Kenia', 'Tanzania': 'Tansania', 'Uganda': 'Uganda',
      'Sudán': 'Sudan', 'Somalia': 'Somalia', 'Eritrea': 'Eritrea',
      'Nigeria': 'Nigeria', 'Ghana': 'Ghana', 'Senegal': 'Senegal',
      'Camerún': 'Kamerun', 'Costa de Marfil': 'Elfenbeinküste',
      'Congo (Rep. Dem.)': 'DR Kongo', 'Congo (Rep.)': 'Republik Kongo',
      'Angola': 'Angola', 'Mozambique': 'Mosambik', 'Zimbabue': 'Simbabwe',
      'Zambia': 'Sambia', 'Sudáfrica': 'Südafrika', 'Namibia': 'Namibia',
      'Malaui': 'Malawi', 'Madagascar': 'Madagaskar',
      'Arabia Saudí': 'Saudi-Arabien', 'Irán': 'Iran', 'Irak': 'Irak',
      'Israel': 'Israel', 'Jordania': 'Jordanien', 'Siria': 'Syrien',
      'Líbano': 'Libanon', 'Yemen': 'Jemen', 'Omán': 'Oman',
      'Emiratos Árabes': 'Vereinigte Arabische Emirate',
      'Kuwait': 'Kuwait', 'Qatar': 'Katar', 'Baréin': 'Bahrain',
      'Palestina': 'Palästina',
      'India': 'Indien', 'Pakistán': 'Pakistan', 'Bangladés': 'Bangladesch',
      'Afganistán': 'Afghanistan', 'Kazajistán': 'Kasachstan',
      'Uzbekistán': 'Usbekistan', 'Nepal': 'Nepal', 'Sri Lanka': 'Sri Lanka',
      'China': 'China', 'Japón': 'Japan', 'Corea del Sur': 'Südkorea',
      'Corea del Norte': 'Nordkorea', 'Vietnam': 'Vietnam',
      'Tailandia': 'Thailand', 'Indonesia': 'Indonesien',
      'Filipinas': 'Philippinen', 'Malasia': 'Malaysia',
      'Singapur': 'Singapur', 'Myanmar': 'Myanmar', 'Camboya': 'Kambodscha',
      'Australia': 'Australien', 'Nueva Zelanda': 'Neuseeland',
      'Fiyi': 'Fidschi', 'Papúa Nueva Guinea': 'Papua-Neuguinea',
    },
  };
}